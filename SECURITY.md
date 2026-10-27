# Security Policy / セキュリティポリシー

ff-privacy-check is a Claude Code plugin that checks a repository for system-side defects that lead to personal-data breaches. Because the tool itself reads code that may contain secrets, we treat vulnerabilities in it as a priority.

ff-privacy-check は、個人情報流出につながるシステム側の欠陥を検査する Claude Code plugin です。検査対象のコードに秘密情報が含まれうるため、本ツール自体の脆弱性は優先して対応します。

## Security maintainer / セキュリティ担当

| Role | Name | Contact |
| --- | --- | --- |
| Security maintainer | Futoshi Okazaki（岡崎 太）, CTO, FeelFlow Inc. | futoshi@feelflow.co.jp |

## Supported versions / サポート対象バージョン

Only the latest release on the main branch receives security fixes.

セキュリティ修正の対象は main ブランチの最新リリースのみです。

## Reporting a vulnerability / 脆弱性の報告

Please **do not open a public issue** for security problems.

セキュリティ上の問題は公開 Issue に**書かないで**ください。

- **Preferred**: use GitHub [Private vulnerability reporting](https://github.com/feel-flow/ff-privacy-check/security/advisories/new) (Security tab → "Report a vulnerability").
  **推奨**: GitHub の Private vulnerability reporting（Security タブ →「Report a vulnerability」）
- **Alternative**: email the security maintainer above.
  **代替**: 上記のセキュリティ担当へメール

Please include the affected version, steps to reproduce, and the expected impact. Reports in English or Japanese are welcome.

影響を受けるバージョン、再現手順、想定される影響を添えてください。英語・日本語どちらでも受け付けます。

## What we consider in scope / 対象とする問題

- Secrets or personal data from the scanned repository leaking into tool output, reports, or logs (e.g., a bypass of the masking rules)
  検査対象の秘密情報や個人情報が、ツール出力・レポート・ログに漏れる（伏せ字規則の回避など）
- The check writing outside the target directory, or making network calls that are not documented
  検査が対象ディレクトリの外へ書き込む、または文書に明記されていない外部通信を行う
- Prompt injection from scanned files that changes the check's behavior or exfiltrates data
  検査対象ファイル内の記述によって検査の挙動が変わる、またはデータが持ち出される
- A finding the tool reports as "not found" when the documented check should have caught it
  文書化された検査項目で検出できるはずの欠陥を見落とす

Out of scope: vulnerabilities in the repository being scanned (report those to its owner), and items listed under "この検査で見つからないもの" in [plugins/ff-privacy-check/README.md](plugins/ff-privacy-check/README.md).

対象外: 検査対象リポジトリ自体の脆弱性（その所有者へ報告してください）、[plugins/ff-privacy-check/README.md](plugins/ff-privacy-check/README.md) の「この検査で見つからないもの」に挙げた項目。

## Our response / 対応の目安

| Step | Target |
| --- | --- |
| Acknowledge receipt / 受領の連絡 | within 5 business days / 5 営業日以内 |
| Initial assessment / 初期評価 | within 14 business days / 14 営業日以内 |
| Fix and advisory / 修正とアドバイザリ公開 | coordinated with the reporter / 報告者と調整のうえ |

We publish fixes as GitHub Security Advisories and credit reporters unless they prefer to stay anonymous.

修正は GitHub Security Advisory として公開し、希望がない限り報告者をクレジットします。
