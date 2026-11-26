import 'dart:io' show Platform;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/brand/brand_config.g.dart';
import '../../core/format/formatters.dart';
import '../../core/security/secret_store.dart';
import '../../core/settings/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../ui/widgets.dart';

final packageInfoProvider = FutureProvider<PackageInfo>((ref) => PackageInfo.fromPlatform());

/// Builds the text copied by "Report a problem". No links, no personal data.
String buildProblemReport({
  required PackageInfo info,
  required String lang,
  required String themeId,
  required String os,
}) => redact(
  [
    'app: ${BrandConfig.appName} ${info.version}+${info.buildNumber} (${info.packageName})',
    'os: $os',
    'language: $lang · theme: $themeId',
    'distribution: ${BrandConfig.distribution} · phase: 0',
    'time: ${DateTime.now().toUtc().toIso8601String()}',
  ].join('\n'),
);

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final lang = context.lang;
    final digits = ref.watch(digitsProvider);
    final info = ref.watch(packageInfoProvider).value;
    final tagline = BrandConfig.taglineByLang[lang] ?? BrandConfig.taglineByLang['en'] ?? '';
    final description = BrandConfig.descriptionByLang[lang] ?? BrandConfig.descriptionByLang['en'] ?? '';
    Future<void> open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

    return SubPage(
      title: l.aboutTitle,
      children: [
        Column(
          children: [
            const SizedBox(height: 8),
            Image.asset(BrandConfig.logoAsset, width: 84, height: 84),
            const SizedBox(height: 10),
            const Text(BrandConfig.appName, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            Text(tagline, style: Theme.of(context).textTheme.bodySmall),
            if (info != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l.aboutVersion(
                    localizeDigits(info.version, lang, digits),
                    localizeDigits(info.buildNumber, lang, digits),
                  ),
                  style: TextStyle(color: t.tx, fontSize: 12.5),
                ),
              ),
          ],
        ),
        if (description.isNotEmpty)
          Text(description, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
        if (BrandConfig.supportEmail.isNotEmpty ||
            BrandConfig.supportTelegram.isNotEmpty ||
            BrandConfig.websiteUrl.isNotEmpty)
          ListGroup(
            children: [
              if (BrandConfig.supportTelegram.isNotEmpty)
                ListRow(
                  leading: Icons.send_rounded,
                  title: l.aboutSupportTelegram,
                  onTap: () => open(BrandConfig.supportTelegram),
                ),
              if (BrandConfig.supportEmail.isNotEmpty)
                ListRow(
                  leading: Icons.mail_outline_rounded,
                  title: l.aboutSupportEmail,
                  subtitle: BrandConfig.supportEmail,
                  onTap: () => open('mailto:${BrandConfig.supportEmail}'),
                ),
              if (BrandConfig.websiteUrl.isNotEmpty)
                ListRow(
                  leading: Icons.language_rounded,
                  title: l.aboutWebsite,
                  onTap: () => open(BrandConfig.websiteUrl),
                ),
            ],
          ),
        GhostButton(
          label: l.aboutReportProblem,
          icon: Icons.bug_report_outlined,
          onPressed: info == null
              ? null
              : () async {
                  final text = buildProblemReport(
                    info: info,
                    lang: lang,
                    themeId: ref.read(themeIdProvider),
                    os: '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
                  );
                  await Clipboard.setData(ClipboardData(text: text));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.aboutReportCopied)));
                  }
                },
        ),
        ListGroup(
          children: [
            ListRow(
              leading: Icons.gavel_rounded,
              title: l.aboutLicenses,
              subtitle: l.aboutLicense,
              onTap: () => showLicensePage(
                context: context,
                applicationName: BrandConfig.appName,
                applicationVersion: info?.version,
                applicationLegalese: BrandConfig.copyright,
              ),
            ),
          ],
        ),
        Center(child: Text(BrandConfig.copyright, style: Theme.of(context).textTheme.bodySmall)),
      ],
    );
  }
}
