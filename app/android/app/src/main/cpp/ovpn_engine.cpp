// Thin JNI glue between app.vpnclient.core.OpenVpnNative (Kotlin) and the OpenVPN 3 core's ClientAPI.
//
// Written for this app. The OpenVPN 3 core (OpenVPN Inc., https://github.com/OpenVPN/openvpn3) is used under
// its MPL-2.0 licence; this file only calls its public ClientAPI (client/ovpncli.hpp) and the TunBuilderBase
// callbacks. "ics-openvpn" was read as a design reference only; none of its code is used here.
//
// Shape of the glue:
//   * Kotlin calls nativeConnect(...) on a worker thread; it blocks until the session ends (that is how
//     ClientAPI::OpenVPNClient::connect() works).
//   * The core calls back (tun builder, socket protect, events, log) on that same thread; every callback is
//     forwarded to the Kotlin interface OpenVpnHost.
//   * stop / pause / resume / reconnect / stats may be called from other threads.
//   * Only one session exists at a time (a VPN service has one tunnel).
#include <openvpn/common/platform.hpp> // defines OPENVPN_PLATFORM_ANDROID before ovpncli.hpp is read

#include <android/log.h>
#include <jni.h>
#include <pthread.h>
#include <sys/socket.h>

#include <algorithm>
#include <atomic>
#include <cstdint>
#include <memory>
#include <mutex>
#include <string>
#include <vector>

#include "ovpncli.hpp"

#include <openssl/crypto.h>
#include <openssl/opensslv.h>

namespace {

constexpr const char *kTag = "OvpnEngine";
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, kTag, __VA_ARGS__)

JavaVM *g_vm = nullptr;
pthread_key_t g_detach_key;
pthread_once_t g_key_once = PTHREAD_ONCE_INIT;

void detach_thread(void *)
{
    if (g_vm)
        g_vm->DetachCurrentThread();
}

void make_key()
{
    pthread_key_create(&g_detach_key, detach_thread);
}

// The JNIEnv of the calling thread (attaching it when the core calls us from one of its own threads).
JNIEnv *env_for_thread()
{
    JNIEnv *env = nullptr;
    if (g_vm->GetEnv(reinterpret_cast<void **>(&env), JNI_VERSION_1_6) == JNI_OK)
        return env;
    JavaVMAttachArgs args{JNI_VERSION_1_6, const_cast<char *>("ovpn-engine"), nullptr};
    if (g_vm->AttachCurrentThread(&env, &args) != JNI_OK)
        return nullptr;
    pthread_once(&g_key_once, make_key);
    pthread_setspecific(g_detach_key, env); // detach when the thread ends
    return env;
}

// ---- UTF-8 <-> UTF-16 (JNI's own "modified UTF-8" mishandles emoji and NUL) --------------------------

std::u16string utf8_to_utf16(const std::string &s)
{
    std::u16string out;
    out.reserve(s.size());
    size_t i = 0;
    const size_t n = s.size();
    while (i < n)
    {
        const unsigned char c = static_cast<unsigned char>(s[i]);
        uint32_t cp = 0xFFFD;
        size_t len = 1;
        if (c < 0x80)
            cp = c;
        else if (c >= 0xC2 && c <= 0xDF && i + 1 < n && (s[i + 1] & 0xC0) == 0x80)
        {
            cp = ((c & 0x1F) << 6) | (s[i + 1] & 0x3F);
            len = 2;
        }
        else if (c >= 0xE0 && c <= 0xEF && i + 2 < n && (s[i + 1] & 0xC0) == 0x80 && (s[i + 2] & 0xC0) == 0x80)
        {
            const uint32_t v = ((c & 0x0F) << 12) | ((s[i + 1] & 0x3F) << 6) | (s[i + 2] & 0x3F);
            if (v >= 0x800 && !(v >= 0xD800 && v <= 0xDFFF))
            {
                cp = v;
                len = 3;
            }
        }
        else if (c >= 0xF0 && c <= 0xF4 && i + 3 < n && (s[i + 1] & 0xC0) == 0x80 && (s[i + 2] & 0xC0) == 0x80
                 && (s[i + 3] & 0xC0) == 0x80)
        {
            const uint32_t v = ((c & 0x07) << 18) | ((s[i + 1] & 0x3F) << 12) | ((s[i + 2] & 0x3F) << 6)
                               | (s[i + 3] & 0x3F);
            if (v >= 0x10000 && v <= 0x10FFFF)
            {
                cp = v;
                len = 4;
            }
        }
        i += len;
        if (cp >= 0x10000)
        {
            cp -= 0x10000;
            out.push_back(static_cast<char16_t>(0xD800 + (cp >> 10)));
            out.push_back(static_cast<char16_t>(0xDC00 + (cp & 0x3FF)));
        }
        else
            out.push_back(static_cast<char16_t>(cp));
    }
    return out;
}

std::string utf16_to_utf8(const jchar *p, jsize n)
{
    std::string out;
    out.reserve(static_cast<size_t>(n));
    for (jsize i = 0; i < n; ++i)
    {
        uint32_t cp = p[i];
        if (cp >= 0xD800 && cp <= 0xDBFF && i + 1 < n && p[i + 1] >= 0xDC00 && p[i + 1] <= 0xDFFF)
        {
            cp = 0x10000 + ((cp - 0xD800) << 10) + (p[i + 1] - 0xDC00);
            ++i;
        }
        else if (cp >= 0xD800 && cp <= 0xDFFF)
            cp = 0xFFFD;
        if (cp < 0x80)
            out.push_back(static_cast<char>(cp));
        else if (cp < 0x800)
        {
            out.push_back(static_cast<char>(0xC0 | (cp >> 6)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        }
        else if (cp < 0x10000)
        {
            out.push_back(static_cast<char>(0xE0 | (cp >> 12)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        }
        else
        {
            out.push_back(static_cast<char>(0xF0 | (cp >> 18)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 12) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | ((cp >> 6) & 0x3F)));
            out.push_back(static_cast<char>(0x80 | (cp & 0x3F)));
        }
    }
    return out;
}

jstring to_jstring(JNIEnv *env, const std::string &s)
{
    const std::u16string u = utf8_to_utf16(s);
    return env->NewString(reinterpret_cast<const jchar *>(u.data()), static_cast<jsize>(u.size()));
}

std::string from_jstring(JNIEnv *env, jstring js)
{
    if (!js)
        return {};
    const jsize n = env->GetStringLength(js);
    const jchar *p = env->GetStringChars(js, nullptr);
    if (!p)
        return {};
    std::string out = utf16_to_utf8(p, n);
    env->ReleaseStringChars(js, p);
    return out;
}

std::vector<std::string> from_jstring_array(JNIEnv *env, jobjectArray arr)
{
    std::vector<std::string> out;
    if (!arr)
        return out;
    const jsize n = env->GetArrayLength(arr);
    for (jsize i = 0; i < n; ++i)
    {
        auto js = static_cast<jstring>(env->GetObjectArrayElement(arr, i));
        out.push_back(from_jstring(env, js));
        env->DeleteLocalRef(js);
    }
    return out;
}

jobjectArray to_jstring_array(JNIEnv *env, const std::vector<std::string> &v)
{
    jclass str = env->FindClass("java/lang/String");
    jobjectArray arr = env->NewObjectArray(static_cast<jsize>(v.size()), str, nullptr);
    for (size_t i = 0; i < v.size(); ++i)
    {
        jstring js = to_jstring(env, v[i]);
        env->SetObjectArrayElement(arr, static_cast<jsize>(i), js);
        env->DeleteLocalRef(js);
    }
    env->DeleteLocalRef(str);
    return arr;
}

// Cached method ids of app.vpnclient.core.OpenVpnHost (see OpenVpnHost.kt; signatures are checked by a test).
struct HostMethods
{
    jmethodID tunNew, tunRemoteAddress, tunAddress, tunRerouteGateway, tunRoute, tunDns, tunSearchDomain, tunMtu,
        tunSessionName, tunAllowFamily, tunEstablish, tunTeardown, protectSocket, onEvent, onLog;
};
HostMethods g_host;

// ---- the client -------------------------------------------------------------------------------------

class EngineClient : public openvpn::ClientAPI::OpenVPNClient
{
  public:
    explicit EngineClient(JNIEnv *env, jobject host)
        : host_(env->NewGlobalRef(host))
    {
    }

    ~EngineClient() override
    {
        if (JNIEnv *env = env_for_thread())
            env->DeleteGlobalRef(host_);
    }

    // ---- LogReceiver / events ----
    void log(const openvpn::ClientAPI::LogInfo &info) override
    {
        JNIEnv *env = env_for_thread();
        if (!env)
            return;
        jstring t = to_jstring(env, info.text);
        env->CallVoidMethod(host_, g_host.onLog, t);
        clear(env);
        env->DeleteLocalRef(t);
    }

    void event(const openvpn::ClientAPI::Event &ev) override
    {
        JNIEnv *env = env_for_thread();
        if (!env)
            return;
        jstring n = to_jstring(env, ev.name);
        jstring i = to_jstring(env, ev.info);
        env->CallVoidMethod(host_, g_host.onEvent, n, i, static_cast<jboolean>(ev.error),
                            static_cast<jboolean>(ev.fatal));
        clear(env);
        env->DeleteLocalRef(n);
        env->DeleteLocalRef(i);
    }

    void acc_event(const openvpn::ClientAPI::AppCustomControlMessageEvent &) override
    {
    }

    // The app never connects to servers that ask for an external key; refuse it clearly.
    void external_pki_cert_request(openvpn::ClientAPI::ExternalPKICertRequest &req) override
    {
        req.error = true;
        req.errorText = "external PKI is not supported";
    }

    void external_pki_sign_request(openvpn::ClientAPI::ExternalPKISignRequest &req) override
    {
        req.error = true;
        req.errorText = "external PKI is not supported";
    }

    // On a connection timeout the app decides (it has the network state); never pause by itself.
    bool pause_on_connection_timeout() override
    {
        return false;
    }

    // The control socket must stay OUT of the tunnel: VpnService.protect(fd).
    bool socket_protect(openvpn_io::detail::socket_type socket, std::string, bool) override
    {
        JNIEnv *env = env_for_thread();
        if (!env)
            return false;
        const jboolean ok = env->CallBooleanMethod(host_, g_host.protectSocket, static_cast<jint>(socket));
        clear(env);
        return ok == JNI_TRUE;
    }

    // ---- TunBuilderBase: everything is forwarded to Kotlin, which owns the VpnService.Builder ----
    bool tun_builder_new() override
    {
        return call_bool(g_host.tunNew);
    }

    bool tun_builder_set_remote_address(const std::string &address, bool ipv6) override
    {
        JNIEnv *env = env_for_thread();
        if (!env)
            return false;
        jstring a = to_jstring(env, address);
        const jboolean ok = env->CallBooleanMethod(host_, g_host.tunRemoteAddress, a, static_cast<jboolean>(ipv6));
        clear(env);
        env->DeleteLocalRef(a);
        return ok == JNI_TRUE;
    }

    bool tun_builder_add_address(const std::string &address, int prefix_length, const std::string &, bool ipv6,
                                 bool) override
    {
        JNIEnv *env = env_for_thread();
        if (!env)
            return false;
        jstring a = to_jstring(env, address);
        const jboolean ok = env->CallBooleanMethod(host_, g_host.tunAddress, a, static_cast<jint>(prefix_length),
                                                   static_cast<jboolean>(ipv6));
        clear(env);
        env->DeleteLocalRef(a);
        return ok == JNI_TRUE;
    }

    bool tun_builder_reroute_gw(bool ipv4, bool ipv6, unsigned int) override
    {
        JNIEnv *env = env_for_thread();
        if (!env)
            return false;
        const jboolean ok = env->CallBooleanMethod(host_, g_host.tunRerouteGateway, static_cast<jboolean>(ipv4),
                                                   static_cast<jboolean>(ipv6));
        clear(env);
        return ok == JNI_TRUE;
    }

    bool tun_builder_add_route(const std::string &address, int prefix_length, int, bool ipv6) override
    {
        return route(address, prefix_length, ipv6, false);
    }

    bool tun_builder_exclude_route(const std::string &address, int prefix_length, int, bool ipv6) override
    {
        return route(address, prefix_length, ipv6, true);
    }

    bool tun_builder_set_dns_options(const openvpn::DnsOptions &dns) override
    {
        JNIEnv *env = env_for_thread();
        if (!env)
            return false;
        // Plain DNS servers only (DNS-over-TLS/HTTPS pushed by a server cannot be handed to VpnService).
        for (const auto &entry : dns.servers)
        {
            const auto &server = entry.second;
            if (server.transport != openvpn::DnsServer::Transport::Unset
                && server.transport != openvpn::DnsServer::Transport::Plain)
                continue;
            for (const auto &addr : server.addresses)
            {
                jstring a = to_jstring(env, addr.address);
                env->CallBooleanMethod(host_, g_host.tunDns, a);
                clear(env);
                env->DeleteLocalRef(a);
            }
        }
        for (const auto &domain : dns.search_domains)
        {
            jstring d = to_jstring(env, domain.domain);
            env->CallBooleanMethod(host_, g_host.tunSearchDomain, d);
            clear(env);
            env->DeleteLocalRef(d);
        }
        return true;
    }

    bool tun_builder_set_mtu(int mtu) override
    {
        JNIEnv *env = env_for_thread();
        if (!env)
            return false;
        const jboolean ok = env->CallBooleanMethod(host_, g_host.tunMtu, static_cast<jint>(mtu));
        clear(env);
        return ok == JNI_TRUE;
    }

    bool tun_builder_set_session_name(const std::string &name) override
    {
        JNIEnv *env = env_for_thread();
        if (!env)
            return false;
        jstring n = to_jstring(env, name);
        const jboolean ok = env->CallBooleanMethod(host_, g_host.tunSessionName, n);
        clear(env);
        env->DeleteLocalRef(n);
        return ok == JNI_TRUE;
    }

    bool tun_builder_set_allow_family(int af, bool allow) override
    {
        JNIEnv *env = env_for_thread();
        if (!env)
            return false;
        const jboolean ok = env->CallBooleanMethod(host_, g_host.tunAllowFamily,
                                                   static_cast<jint>(af == AF_INET6 ? 6 : 4),
                                                   static_cast<jboolean>(allow));
        clear(env);
        return ok == JNI_TRUE;
    }

    // Proxies, WINS: not applicable to an app-wide VPN on Android; accepted and ignored.
    bool tun_builder_add_proxy_bypass(const std::string &) override { return true; }
    bool tun_builder_set_proxy_auto_config_url(const std::string &) override { return true; }
    bool tun_builder_set_proxy_http(const std::string &, int) override { return true; }
    bool tun_builder_set_proxy_https(const std::string &, int) override { return true; }
    bool tun_builder_add_wins_server(const std::string &) override { return true; }

    // The tunnel is rebuilt on every (re)connect; never persisted.
    bool tun_builder_persist() override
    {
        return false;
    }

    int tun_builder_establish() override
    {
        JNIEnv *env = env_for_thread();
        if (!env)
            return -1;
        const jint fd = env->CallIntMethod(host_, g_host.tunEstablish);
        clear(env);
        return fd;
    }

    void tun_builder_teardown(bool disconnect) override
    {
        JNIEnv *env = env_for_thread();
        if (!env)
            return;
        env->CallVoidMethod(host_, g_host.tunTeardown, static_cast<jboolean>(disconnect));
        clear(env);
    }

  private:
    static void clear(JNIEnv *env)
    {
        if (env->ExceptionCheck())
        {
            env->ExceptionDescribe();
            env->ExceptionClear();
        }
    }

    bool call_bool(jmethodID m)
    {
        JNIEnv *env = env_for_thread();
        if (!env)
            return false;
        const jboolean ok = env->CallBooleanMethod(host_, m);
        clear(env);
        return ok == JNI_TRUE;
    }

    bool route(const std::string &address, int prefix, bool ipv6, bool exclude)
    {
        JNIEnv *env = env_for_thread();
        if (!env)
            return false;
        jstring a = to_jstring(env, address);
        const jboolean ok = env->CallBooleanMethod(host_, g_host.tunRoute, a, static_cast<jint>(prefix),
                                                   static_cast<jboolean>(ipv6), static_cast<jboolean>(exclude));
        clear(env);
        env->DeleteLocalRef(a);
        return ok == JNI_TRUE;
    }

    jobject host_;
};

std::mutex g_mutex;
std::shared_ptr<EngineClient> g_client;

std::shared_ptr<EngineClient> current()
{
    std::lock_guard<std::mutex> lock(g_mutex);
    return g_client;
}

// "key=value" options from Kotlin.
std::string opt(const std::vector<std::string> &opts, const std::string &key, const std::string &fallback = "")
{
    const std::string prefix = key + "=";
    for (const auto &o : opts)
        if (o.compare(0, prefix.size(), prefix) == 0)
            return o.substr(prefix.size());
    return fallback;
}

int opt_int(const std::vector<std::string> &opts, const std::string &key, int fallback)
{
    const std::string v = opt(opts, key);
    if (v.empty())
        return fallback;
    try
    {
        return std::stoi(v);
    }
    catch (...)
    {
        return fallback;
    }
}

openvpn::ClientAPI::Config make_config(const std::string &profile, const std::vector<std::string> &opts)
{
    openvpn::ClientAPI::Config cfg;
    cfg.content = profile;
    cfg.guiVersion = opt(opts, "gui", "android 1");
    cfg.platformVersion = opt(opts, "platform");
    cfg.connTimeout = opt_int(opts, "conn_timeout", 30);
    cfg.tlsVersionMinOverride = opt(opts, "tls_min", "default");
    cfg.tlsCertProfileOverride = opt(opts, "cert_profile", "legacy-default");
    cfg.protoOverride = opt(opts, "proto");
    cfg.compressionMode = opt(opts, "compression", "no");
    cfg.googleDnsFallback = false; // the app supplies its own fallback DNS
    cfg.autologinSessions = true;
    cfg.retryOnAuthFailed = false;
    cfg.enableRouteEmulation = opt_int(opts, "route_emulation", 1) != 0; // Android < 13 has no excluded routes
    cfg.allowLocalLanAccess = opt_int(opts, "allow_lan", 0) != 0;
    // "legacy": single DES / BF-CBC / RC2 (needs OpenSSL's legacy provider, which this build leaves out): off.
    cfg.enableLegacyAlgorithms = opt_int(opts, "legacy", 0) != 0;
    // Servers that only speak AES-CBC (MikroTik RouterOS, old OpenVPN 2.3 setups) need the client to offer the
    // non-preferred data-channel ciphers too; without it the negotiation ends in "no shared cipher".
    cfg.enableNonPreferredDCAlgorithms = opt_int(opts, "nonpreferred_dc", 1) != 0;
    return cfg;
}

// the process-wide init the core needs (random generator, SSL library)
openvpn::ClientAPI::OpenVPNClientHelper &helper()
{
    static openvpn::ClientAPI::OpenVPNClientHelper h;
    return h;
}

// ---- native methods ---------------------------------------------------------------------------------

jstring n_version(JNIEnv *env, jclass)
{
    std::string v = openvpn::ClientAPI::OpenVPNClientHelper::platform();
    v += " | " + std::string(OpenSSL_version(OPENSSL_VERSION));
    return to_jstring(env, v);
}

jstring n_self_test(JNIEnv *env, jclass)
{
    return to_jstring(env, helper().crypto_self_test());
}

// -> [error("1"/"0"), message, autologin("1"/"0"), remoteHost, remotePort, remoteProto, vpnCaPresent("1"/"0")]
jobjectArray n_eval(JNIEnv *env, jclass, jstring jprofile, jobjectArray jopts)
{
    const std::string profile = from_jstring(env, jprofile);
    const auto opts = from_jstring_array(env, jopts);
    openvpn::ClientAPI::EvalConfig ev = helper().eval_config(make_config(profile, opts));
    return to_jstring_array(env, {ev.error ? "1" : "0", ev.message, ev.autologin ? "1" : "0", ev.remoteHost,
                                  ev.remotePort, ev.remoteProto, ev.vpnCa.empty() ? "0" : "1"});
}

// Blocks until the session ends. Returns "" after a clean stop, else "status: message".
jstring n_connect(JNIEnv *env, jclass, jobject host, jstring jprofile, jstring juser, jstring jpass,
                  jobjectArray jopts)
{
    auto client = std::make_shared<EngineClient>(env, host);
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        if (g_client)
            return to_jstring(env, "busy: a session is already running");
        g_client = client;
    }
    std::string result;
    try
    {
        const std::string profile = from_jstring(env, jprofile);
        const auto opts = from_jstring_array(env, jopts);
        helper();
        openvpn::ClientAPI::EvalConfig ev = client->eval_config(make_config(profile, opts));
        if (ev.error)
        {
            result = "config: " + ev.message;
        }
        else
        {
            const std::string user = from_jstring(env, juser);
            const std::string pass = from_jstring(env, jpass);
            if (!ev.autologin || !user.empty())
            {
                openvpn::ClientAPI::ProvideCreds creds;
                creds.username = user;
                creds.password = pass;
                const auto st = client->provide_creds(creds);
                if (st.error)
                    result = "credentials: " + st.message;
            }
            if (result.empty())
            {
                const auto st = client->connect();
                if (st.error)
                    result = (st.status.empty() ? std::string("error") : st.status) + ": " + st.message;
            }
        }
    }
    catch (const std::exception &e)
    {
        result = std::string("exception: ") + e.what();
    }
    catch (...)
    {
        result = "exception: unknown";
    }
    {
        std::lock_guard<std::mutex> lock(g_mutex);
        g_client.reset();
    }
    return to_jstring(env, result);
}

void n_stop(JNIEnv *, jclass)
{
    if (auto c = current())
        c->stop();
}

void n_pause(JNIEnv *env, jclass, jstring reason)
{
    if (auto c = current())
        c->pause(from_jstring(env, reason));
}

void n_resume(JNIEnv *, jclass)
{
    if (auto c = current())
        c->resume();
}

void n_reconnect(JNIEnv *, jclass, jint seconds)
{
    if (auto c = current())
        c->reconnect(seconds);
}

// -> [tunBytesIn, tunBytesOut, transportBytesIn, transportBytesOut] (zeros without a session)
jlongArray n_stats(JNIEnv *env, jclass)
{
    jlong v[4] = {0, 0, 0, 0};
    if (auto c = current())
    {
        const auto tun = c->tun_stats();
        const auto net = c->transport_stats();
        v[0] = tun.bytesIn;
        v[1] = tun.bytesOut;
        v[2] = net.bytesIn;
        v[3] = net.bytesOut;
    }
    jlongArray arr = env->NewLongArray(4);
    env->SetLongArrayRegion(arr, 0, 4, v);
    return arr;
}

// -> [serverHost, serverPort, serverProto, serverIp, vpnIp4, vpnIp6, mtu, tunName] or empty
jobjectArray n_connection_info(JNIEnv *env, jclass)
{
    std::vector<std::string> v;
    if (auto c = current())
    {
        const auto ci = c->connection_info();
        if (ci.defined)
            v = {ci.serverHost, ci.serverPort, ci.serverProto, ci.serverIp, ci.vpnIp4, ci.vpnIp6, ci.vpnMtu,
                 ci.tunName};
    }
    return to_jstring_array(env, v);
}

const JNINativeMethod kMethods[] = {
    {"nativeVersion", "()Ljava/lang/String;", reinterpret_cast<void *>(n_version)},
    {"nativeSelfTest", "()Ljava/lang/String;", reinterpret_cast<void *>(n_self_test)},
    {"nativeEval", "(Ljava/lang/String;[Ljava/lang/String;)[Ljava/lang/String;", reinterpret_cast<void *>(n_eval)},
    {"nativeConnect",
     "(Lapp/vpnclient/core/OpenVpnHost;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;[Ljava/lang/String;)"
     "Ljava/lang/String;",
     reinterpret_cast<void *>(n_connect)},
    {"nativeStop", "()V", reinterpret_cast<void *>(n_stop)},
    {"nativePause", "(Ljava/lang/String;)V", reinterpret_cast<void *>(n_pause)},
    {"nativeResume", "()V", reinterpret_cast<void *>(n_resume)},
    {"nativeReconnect", "(I)V", reinterpret_cast<void *>(n_reconnect)},
    {"nativeStats", "()[J", reinterpret_cast<void *>(n_stats)},
    {"nativeConnectionInfo", "()[Ljava/lang/String;", reinterpret_cast<void *>(n_connection_info)},
};

struct HostMethodSpec
{
    jmethodID *slot;
    const char *name;
    const char *sig;
};

} // namespace

extern "C" JNIEXPORT jint JNICALL JNI_OnLoad(JavaVM *vm, void *)
{
    g_vm = vm;
    JNIEnv *env = nullptr;
    if (vm->GetEnv(reinterpret_cast<void **>(&env), JNI_VERSION_1_6) != JNI_OK)
        return JNI_ERR;

    jclass native = env->FindClass("app/vpnclient/core/OpenVpnNative");
    if (!native || env->RegisterNatives(native, kMethods, sizeof(kMethods) / sizeof(kMethods[0])) != JNI_OK)
    {
        LOGE("RegisterNatives failed");
        return JNI_ERR;
    }

    jclass host = env->FindClass("app/vpnclient/core/OpenVpnHost");
    if (!host)
    {
        LOGE("OpenVpnHost not found");
        return JNI_ERR;
    }
    const HostMethodSpec specs[] = {
        {&g_host.tunNew, "tunNew", "()Z"},
        {&g_host.tunRemoteAddress, "tunRemoteAddress", "(Ljava/lang/String;Z)Z"},
        {&g_host.tunAddress, "tunAddress", "(Ljava/lang/String;IZ)Z"},
        {&g_host.tunRerouteGateway, "tunRerouteGateway", "(ZZ)Z"},
        {&g_host.tunRoute, "tunRoute", "(Ljava/lang/String;IZZ)Z"},
        {&g_host.tunDns, "tunDns", "(Ljava/lang/String;)Z"},
        {&g_host.tunSearchDomain, "tunSearchDomain", "(Ljava/lang/String;)Z"},
        {&g_host.tunMtu, "tunMtu", "(I)Z"},
        {&g_host.tunSessionName, "tunSessionName", "(Ljava/lang/String;)Z"},
        {&g_host.tunAllowFamily, "tunAllowFamily", "(IZ)Z"},
        {&g_host.tunEstablish, "tunEstablish", "()I"},
        {&g_host.tunTeardown, "tunTeardown", "(Z)V"},
        {&g_host.protectSocket, "protectSocket", "(I)Z"},
        {&g_host.onEvent, "onEvent", "(Ljava/lang/String;Ljava/lang/String;ZZ)V"},
        {&g_host.onLog, "onLog", "(Ljava/lang/String;)V"},
    };
    for (const auto &s : specs)
    {
        *s.slot = env->GetMethodID(host, s.name, s.sig);
        if (!*s.slot)
        {
            LOGE("OpenVpnHost.%s%s not found", s.name, s.sig);
            return JNI_ERR;
        }
    }
    return JNI_VERSION_1_6;
}
