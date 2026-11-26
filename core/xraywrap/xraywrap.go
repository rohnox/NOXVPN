// Package xraywrap runs an Xray-core instance next to sing-box inside the same
// gomobile library (two gomobile libraries cannot live in one APK).
//
// It is only used for servers sing-box cannot speak (VLESS Encryption with
// X25519 / ML-KEM-768, XHTTP). Xray only exposes local SOCKS inbounds
// (127.0.0.1, random port, random user/password); sing-box keeps doing TUN,
// DNS and routing and reaches these servers through those SOCKS inbounds.
package xraywrap

import (
	"bytes"
	"sync"
	"syscall"

	"github.com/xtls/xray-core/core"
	"github.com/xtls/xray-core/infra/conf/serial"
	_ "github.com/xtls/xray-core/main/distro/all"
	"github.com/xtls/xray-core/transport/internet"
)

// Protector keeps Xray's own sockets out of the VPN (VpnService.protect).
type Protector interface {
	Protect(fd int32) bool
}

var (
	mu        sync.Mutex
	instance  *core.Instance
	protector Protector
	hookOnce  sync.Once
)

// SetProtector sets (or clears, with nil) the socket protector used for every
// outgoing Xray connection.
func SetProtector(p Protector) {
	mu.Lock()
	protector = p
	mu.Unlock()
	hookOnce.Do(func() {
		internet.RegisterDialerController(func(network, address string, c syscall.RawConn) error {
			mu.Lock()
			p := protector
			mu.Unlock()
			if p == nil {
				return nil
			}
			return c.Control(func(fd uintptr) { p.Protect(int32(fd)) })
		})
	})
}

// Start starts Xray with a JSON config, stopping any running instance first.
func Start(configJSON string) error {
	mu.Lock()
	defer mu.Unlock()
	stopLocked()
	cfg, err := serial.LoadJSONConfig(bytes.NewReader([]byte(configJSON)))
	if err != nil {
		return err
	}
	inst, err := core.New(cfg)
	if err != nil {
		return err
	}
	if err := inst.Start(); err != nil {
		_ = inst.Close()
		return err
	}
	instance = inst
	return nil
}

// Check parses and builds a config without starting it (for clear errors).
func Check(configJSON string) error {
	cfg, err := serial.LoadJSONConfig(bytes.NewReader([]byte(configJSON)))
	if err != nil {
		return err
	}
	inst, err := core.New(cfg)
	if err != nil {
		return err
	}
	return inst.Close()
}

// Stop stops the running instance (no-op when nothing runs).
func Stop() error {
	mu.Lock()
	defer mu.Unlock()
	return stopLocked()
}

func stopLocked() error {
	if instance == nil {
		return nil
	}
	err := instance.Close()
	instance = nil
	return err
}

// Running reports whether an instance is running.
func Running() bool {
	mu.Lock()
	defer mu.Unlock()
	return instance != nil
}

// Version is the Xray-core version linked in.
func Version() string { return core.Version() }
