# プレくじ Ver.1.2 開発管理

## STEP03.2 AdMobテスト広告

基準は `main` の `a2b029d`（`v1.1.0`）。Ver.1.1の管理記録は [update_plan.md](update_plan.md)。`feature/prekuji-admob-update` で実装。今回の製品差分は広告関連に限定し、プロジェクトの版・ビルド番号は従来の設定を維持した。

| 要求 | 実装・受入結果 |
|---|---|
| REQ-AD-01 | **PASS**。Swift Package ManagerでGoogle Mobile Ads **13.0.0** を完全固定し、推移依存のUMP **3.1.0** を `Package.resolved` に記録。Debug・Releaseの最小OS設定は17.0。iOS 17.5で実行確認。 |
| REQ-AD-02・03 | **PASS**。両シミュレーターでホーム下部に適応型バナー1枠と「Test mode」を確認。作成、参加者入力、抽選詳細、参加者・幹事の結果、QR表示・読み取り画面は遷移完了後に広告なし。 |
| REQ-AD-04 | **PASS（模擬取得失敗）**。Debugの `--simulate-ad-load-failure` で広告読み込みを実行せず、SDKと同じ失敗コールバックに未接続エラーを渡した。iOS 26.4で広告枠なしのホーム、保存済み履歴・結果、作成画面とQR画面への遷移を確認。実際の回線切断、地域ごとの同意拒否・撤回の実機試験は未確認。 |
| REQ-AD-05 | **PASS**。DebugはGoogle公式サンプルアプリIDとバナーIDを使用。Releaseで許可フラグが `NO` またはIDが未設定・不正・公式デモIDの場合、広告と同意モジュールを起動しない。最終Release成果物は `NO`、広告ユニットID空欄。 |
| REQ-AD-06 | **実装済み／本番判定保留**。初回の表示前にUMPで同意情報を更新し、必要時にフォームを提示する。広告要求は `canRequestAds` が真の場合のみ。必要時のみホーム下部にプライバシー設定の入口を設置。SDK計測開始を遅延、パブリッシャーのファーストパーティIDとパーソナライズを無効にし、全要求に `npa=1`。ATT要求やIDFAへのアクセスコードは追加していない。 |
| REQ-AD-07 | **PASS（差分レビュー）**。広告モジュールに渡す値は設定と広告枠の幅・高さのみ。広告要求には `npa=1` のみを追加し、参加者名・ジャンル・予算・抽選結果・QR内容を指定しない。 |
| REQ-AD-08・09 | **PASS**。SwiftDataモデル、保存形式、製品Bundle ID、QR形式、抽選コードに差分なし。広告の設定とGoogle SDK依存を `GiftExchange/Advertising/` に分離し、ホーム画面の下部枠だけで接続する。Firebase・メディエーションなし。 |

Google公式の[SPMマニフェスト](https://raw.githubusercontent.com/googleads/swift-package-manager-google-mobile-ads/13.0.0/Package.swift)、[テスト広告ID](https://developers.google.com/admob/ios/test-ads)、[UMP設定](https://developers.google.com/admob/ios/privacy)を参照。

### ビルドと回帰

- Xcode 26.4で最終Debugシミュレータービルド、Release実機向け署名なしビルドが成功。カメラ権限文、最小OS、Release側の製品Bundle IDを成果物で確認。テスト時は製品データの保護のため別Bundle IDをビルド時に指定した。
- iOS 17.5（iPhone 15）と、利用可能な最新ランタイムiOS 26.4（iPhone 17 Pro）で実行。ホーム下部のテスト広告、各主要画面の広告非表示、ホーム再入場後の1枠表示を確認。iOS 17.5では回転後も1枠。
- 両ランタイムで3名の参加者を登録してグループを作成、抽選・再抽選、結果一覧・QR表示、QR読取画面までの遷移を確認。再起動後、隔離ストアで両方とも1グループ・3参加者・紐付き結果3件を確認。実機でのQRカメラ読取は今回未実施。
- iOS 17.0〜17.4での実行は未確認。広告を配信したままの長時間試験、実機での縦横回転・QR、実回線切断、UMPの地域別フォームとプライバシー設定からの撤回は未確認。本番広告の試験は行っていない。

### 本番を有効にする前のプライバシー確認と申告案

**現時点で本番広告は停止。** `ADMOB_PRODUCTION_PRIVACY_APPROVED` は `NO` のまま。追跡なしを検証できるまで本番IDへの変更やフラグの有効化は行わない。Googleの説明では非パーソナライズ広告でも頻度制御・集計に識別子を使う場合がある。今回のGoogle Mobile Ads 13.0.0の同梱マニフェストにはDevice IDの追跡用途が記載されている。UMP 3.1.0の同梱マニフェストのデータ種別には追跡用途の宣言はなかった。テスト表示は本番動作の証明にはならない。 [Googleの配信モード](https://developers.google.com/admob/ios/privacy/ad-serving-modes) [Appleのプライバシー申告](https://developer.apple.com/app-store/app-privacy-details/)

| 申告対象の候補 | 目的と確認点 |
|---|---|
| おおよその位置情報・端末ID | IPから推定した位置情報や端末識別子の実収集を確認し、該当する第三者広告・分析目的と端末への関連付けを申告する。追跡に当たる使い方を排除・実証できなければ配信は無効のまま。 |
| 広告データ・製品の操作 | 広告表示・操作などが送信される場合は、第三者広告・分析の目的と関連付けを申告する。 |
| クラッシュ・パフォーマンス・その他の診断 | SDKの収集内容と目的を配布構成で確認し申告する。 |
| UMPによる同意管理 | おおよその位置情報、パフォーマンス、製品の操作をアプリ機能の候補として確認する。 |

提出前に最終アーカイブのプライバシーレポートと実際のSDK設定・通信を照合し、App Store Connectのプライバシー情報、利用者に示すプライバシーポリシー、配信地域別の同意設定を更新する。AdMob管理画面ではIDFAメッセージ、追跡を前提とする機能、メディエーションを有効にしない。既存の配信地域でも、Googleの同意要件が対象とする地域を個別に確認する。SKAdNetworkを使う場合は用途と申告を確認して別途設定する。 [GoogleのSDKデータ開示](https://developers.google.com/admob/ios/privacy/data-disclosure) [Googleの地域別同意ガイド](https://developers.google.com/admob/ios/privacy/gdpr)

年齢は取得せず、UMP・広告の両方に同意年齢未満として扱う設定を付け、Google広告のコンテンツ上限をGとした。TFUAはCOPPA上の子ども向け指定やApp StoreのKids Categoryへの適合を代替しない。本番前に利用者層と配信地域を確認し、必要な子ども向け設定、AdMob上のカテゴリ・広告主ブロック、掲載されるクリエイティブを確認する。Appleの子ども向け要件や追跡なし方針を満たせなければ配信停止を維持する。 [Googleの広告ターゲティング設定](https://developers.google.com/admob/ios/targeting) [Apple App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)

## STEP03.3.1 プライバシー対応と本番有効化の判断

開始時は `feature/prekuji-admob-update` の `cec73c1`。依存はGoogle Mobile Ads 13.0.0、UMP 3.1.0のまま。同梱マニフェストは実際に解決した両XCFrameworkとビルド成果物で確認し、改変していない。Googleの現行データ開示ガイドと、固定バージョンの同梱資料は区別して使用した。 [Google Mobile Adsリリースノート](https://developers.google.com/admob/ios/rel-notes) [UMPリリースノート](https://developers.google.com/admob/ios/privacy/download) [Googleのデータ開示](https://developers.google.com/admob/ios/privacy/data-disclosure)

### 追跡の判断と実装

**追跡なしでの本番配信可否は未確認。本番広告は無効を維持する。** Appleの定義では、他社のアプリ・サイト等のデータと利用者または端末を結び付けて広告ターゲティングや広告測定を行うこと、またはデータブローカーと共有することが追跡に当たる。IDFAを使わなくても成立し得る。非パーソナライズ広告も、頻度制御や集計に識別子を使う場合がある。同梱Mobile Adsマニフェストの端末IDの追跡宣言は、特定のリクエストで追跡が発生した証拠ではない。同様に宣言に追跡用途がないデータについても、本番構成の処理が追跡に当たらないという実測結果は得ていない。 [Appleのプライバシー申告・追跡定義](https://developer.apple.com/app-store/app-privacy-details/) [Googleの配信モード](https://developers.google.com/admob/ios/privacy/ad-serving-modes)

- ATT要求・IDFA取得コードを追加せず、計測初期化の遅延、`npa=1`、パブリッシャーのパーソナライズ無効、G上限、メディエーションなしを維持。UMPに同意同期IDを設定せず、参加者・抽選・QRデータをSDKへ渡さない。
- Google公式の `setPublisherFirstPartyIDEnabled(false)` をMobile Adsの起動前に呼ぶ既存設定を維持。デフォルト有効のパブリッシャー用IDを停止し、そのIDを使う広告関連性・計測に影響し得る。この設定が止める範囲は当該IDで、他の端末識別子やGoogle側のデータ結合まで停止する設定ではない。 [Googleのプライバシー設定](https://developers.google.com/admob/ios/privacy/strategies)
- UMP・広告要求の両方にTFUAを設定。年齢情報を収集せず全利用者に適用するため、成人にも同意年齢未満の処理が及び、同意フォームの問い合わせ・広告のパーソナライズや第三者広告ベンダーへの要求が抑制され、配信機会が減る可能性がある。4+はコンテンツの年齢区分。児童を主対象とするか、Kids CategoryやCOPPA上の扱いは別途判断する。G上限・TFUAを児童向け広告ポリシーへの適合証明には使わない。 [Appleの年齢区分](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions/) [Appleの子ども向けガイド](https://developer.apple.com/kids/) [GoogleのTFUA解説](https://developers.google.com/admob/ios/privacy/gdpr) [Googleのコンテンツ・年齢設定](https://developers.google.com/admob/ios/targeting)

### UMP・回帰検証

ホーム下部の「広告のプライバシー設定」は、UMPが入口を必要と判定した場合に表示する既存導線を維持。今回、入口を開いた時点でバナーを取り除き、フォームの成功・失敗を問わず、現在の起動中は広告を再要求しないよう変更した。次回起動時には再度UMPを確認する。初回の同意情報取得に失敗した起動では広告を要求せず、フォーム失敗時や広告要求不可の場合もバナーを出さない。`canRequestAds` と `obtained` はユーザーが許可した証明に使わない。 [UMP設定・同意状態とプライバシー導線](https://developers.google.com/admob/ios/privacy) [米国州法向けのRDP・GPP設定](https://developers.google.com/admob/ios/privacy/us-states)

| ケース | 観測・判定 |
|---|---|
| iOS 17.5、EEAをデバッグ指定 | `obtained`、`canRequestAds=true`、入口不要。公式テストバナーを受信。肯定同意の取得や、フォームの実表示は確認していない。 |
| iOS 26.4、米国規制州をデバッグ指定 | `notRequired`、`canRequestAds=true`、入口不要。公式テストバナーを受信。 |
| iOS 17.5、その他地域をデバッグ指定 | `notRequired`、`canRequestAds=true`、入口不要。公式テストバナーを受信。 |
| iOS 26.4、同意情報の取得失敗を模擬 | Debug限定の `--simulate-ump-update-failure` で未接続エラーを注入。同意状態は `unknown`、広告要求不可。既存履歴のあるホームを維持。実回線切断は未確認。 |
| 同意拒否、撤回、再起動後の選択反映 | 未確認。公式デモIDと全利用者TFUAの組み合わせでは入口不要となり、実際の拒否・撤回操作を再現できなかった。入口を開いた時点で停止する処理は差分レビューで確認。 |

最終Debugシミュレーター向け・Release実機向け署名なしビルドに成功。広告のホーム限定、模擬広告取得失敗および主要機能のSTEP03.2検証を引き継ぐ。今回の製品コード差分は広告モジュールのみで、既存機能、保存形式、QR形式、Bundle ID、最低OSに差分なし。iOS 17.0〜17.4は実行未確認。

### App Store Connect プライバシー申告案

以下の「関連付け／追跡」は同梱マニフェストに記載された値。**申告の確定値ではない。** SDKが実際に収集するデータ、送信先での利用・結合、最終アーカイブのプライバシーレポートを照合してから申告する。IPアドレスは実際の用途に応じて分類し、位置推定への利用は「おおよその位置情報」の候補。なお「開発者広告」はSDKの宣言に含まれる目的であり、本アプリでの実利用は未確認。

| SDK／データの種類 | 同梱宣言の目的 | 関連付け | 追跡 |
|---|---|---|---|
| Mobile Ads／おおよその位置情報 | 第三者広告、開発者広告、分析 | あり | なし |
| Mobile Ads／端末ID | 第三者広告、開発者広告、分析 | あり | **あり** |
| Mobile Ads／広告データ | 第三者広告、開発者広告、分析 | あり | なし |
| Mobile Ads／製品の操作 | 第三者広告、開発者広告、分析 | あり | なし |
| Mobile Ads／パフォーマンスデータ | 第三者広告、開発者広告、分析 | なし | なし |
| Mobile Ads／クラッシュデータ | 分析 | なし | なし |
| Mobile Ads／その他の診断データ | 第三者広告、開発者広告、分析 | なし | なし |
| UMP／おおよその位置情報 | アプリ機能 | なし | なし |
| UMP／パフォーマンスデータ | アプリ機能 | なし | なし |
| UMP／製品の操作 | アプリ機能 | なし | なし |

### プライバシーポリシー改定案（日本語・本番配信の確認後に公開する文案）

**プレくじ プライバシーポリシー**

制定・改定日 ［公開時記入］／運営者・お問い合わせ先 ［公開時記入］

プレくじでは、グループ名、参加者名、プレゼントのジャンル、予算、抽選結果など、利用者が作成した情報を端末に保存し、抽選・履歴表示に使用します。結果をQRコードで共有すると、QRコードを読み取った相手が、対象の参加者名や結果などを確認できます。カメラはアプリ内でQRコードを読み取るために使用します。QRコードの内容や抽選に入力した情報を、広告サービスに送信することはありません。

広告を有効にしたバージョンでは、ホームにGoogle AdMobの広告を表示し、地域に応じたプライバシー設定の管理にGoogle User Messaging Platformを利用します。これらのサービスは、広告の表示・測定、同意の管理、不正防止や動作診断のため、IPアドレス、広告への操作、端末・アプリに関する技術情報等を処理する場合があります。実際に利用するデータの種類、目的、関連付けの有無は、確認後に本ポリシーとApp Storeのプライバシー情報へ反映します。Googleにおける処理の詳細は [Googleのサービスを使用するサイトやアプリから収集した情報のGoogleによる使用](https://policies.google.com/technologies/partner-sites?hl=ja) をご覧ください。

地域や設定に応じてホームに「広告のプライバシー設定」が表示されます。表示される場合は、そこから選択内容を確認・変更できます。広告を表示できない場合も、抽選・履歴・QR共有の機能を利用できます。端末内のグループと関連する結果は、アプリの履歴画面で削除できます。お問い合わせやデータの取扱いに関するご相談は、上記の連絡先までご連絡ください。

公開前に、確認した収集項目と利用目的、保存期間または決定基準、利用者の権利と問い合わせ方法、必要な地域別の開示を確定して記入する。

### 本番有効化の受入条件

1. AdMob側で製品アプリID・バナーID、配信地域ごとのメッセージ、対象者区分、G上限、カテゴリ制限、IDFAメッセージなし、メディエーションなしを確認する。プログラマティック制限付き広告は不正トラフィック対策のためローカル保存を使う場合があるので、利用の可否と管理画面の設定を別途確認する。 [Googleの制限付き広告](https://support.google.com/admob/answer/10105530)
2. 対象地域ごとの初回・拒否・撤回・再起動・実回線切断・既存同意の失効を、配信設定と同等の検証構成で公式テスト配信を使って確認する。広告を許可しない選択を保存した後、再起動後も意図しない要求・配信がないことを確かめる。UMPの適格性だけで区別できない場合は、明示的な配信停止の選択または対象地域の配信停止を設計する。
3. 固定SDKバージョンで実機通信、同梱宣言、提供元の処理用途を確認する。端末で観測した通信だけではサーバー側の結合や再利用を立証できないため、設定と提供元の資料も照合する。Appleの追跡なし方針と児童向け要件を満たす根拠が揃わなければ配信を停止したままとする。
4. 申告・ポリシー更新と開発者承認後に限り、Releaseの `ADMOB_APP_ID`・`ADMOB_BANNER_ID` と `ADMOB_PRODUCTION_PRIVACY_APPROVED` を設定する。今回は未設定／`NO` を維持し、本番広告・push・マージ・提出を行わない。

## STEP03.4.2 共通開発者サイトの公開前確認

公開サイトの作業元 `feature/shared-apps-site`（`0b3c252`）と履歴は保持。リモートmain `e538600` から `feature/shared-apps-public` を分離し、公開用HTML・CSS・公開案内だけを取り込む。日英のVer.1.2広告ポリシー草案は、両Gitリポジトリの外にあるローカル専用の `prekuji-private-management` に原文のまま保管した。公開候補には草案、内部管理情報、草案付きコミットを含めない。

### Pages公開後の確認とApp Store Connect

1. 承認済みの公開ブランチだけを公開元へ反映し、トップから両アプリへの導線、各アプリの日英表示とページ内アンカーをスマートフォン・PCで確認する。
2. 下表の公開予定URL、DangoStackの既存 `/privacy.html`・`/support.html` とアプリ別の案内URL、サイトルートの `/app-ads.txt` を取得する。プライバシーポリシーと `app-ads.txt` の内容を従来と比較し、メール作成画面の宛先、App Storeリンク、プレくじからの現行Notionへの案内を確認する。公開用ツリーと履歴から草案が取得できないことを確認する。
3. Pagesの確認後、App Store Connectの登録値と公開ストア表示を照合する。Marketing URL・Support URLは各ローカライズを確認する。「プライバシーに関する選択肢」のURLは任意項目として登録状況を確認し、案内先が確定するまで追加しない。今回は設定を変更していない。 [Appleのバージョン情報](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information) [AppleのAppプライバシー設定](https://developer.apple.com/help/app-store-connect/manage-app-information/manage-app-privacy)

| アプリ | App Store Connectの項目 | 現状と公開後の扱い |
|---|---|---|
| DangoStack | プライバシーポリシーURL | 公開ストアに掲載の `https://ksasaki-gh.github.io/privacy.html` を維持。 |
| DangoStack | サポートURL | 登録値を要照合。既存の `https://ksasaki-gh.github.io/support.html` を維持する方針。 |
| DangoStack | Marketing URL | 公開ストアに共通ルートへのリンクあり。項目の登録値を確認し、アプリ専用の `https://ksasaki-gh.github.io/dangostack/` を候補にする。 |
| プレくじ | プライバシーポリシーURL | 現在はNotion。公開確認と承認後、Ver.1.1用の日英ページ `https://ksasaki-gh.github.io/prekuji/privacy.html` へ切替候補。 |
| プレくじ | サポートURL | 登録値を要照合。公開確認後の候補は `https://ksasaki-gh.github.io/prekuji/support.html`。 |
| プレくじ | Marketing URL | 登録値を要照合。公開確認後の候補は `https://ksasaki-gh.github.io/prekuji/`。 |

外部の公開掲載情報は [DangoStack](https://apps.apple.com/jp/app/id6818542426) と [プレくじ](https://apps.apple.com/jp/app/id6767099150) を照合した。App Store Connectの登録値は未閲覧。

### DangoStackへの引継ぎ

**先行確認の対象**。ローカルのDangoStackソースでは、UMP情報取得・フォームエラー後もSDKの `canRequestAds` を読み取り、広告開始判定に使う。保存済みの許可状態が残るケースと、拒否・撤回後の広告要求を現行公開構成で優先的に検証する。リワード・インタースティシャルの要求は素の `Request()` で、確認した経路に非パーソナライズの明示やPublisher first-party ID停止は見当たらない。公開版のソース対応・管理画面・実通信を照合していないため、実際の追跡や申告不一致は未確定。DangoStackは製品コード、既存ポリシー、管理画面を変更していない。

### プレくじVer.1.2公開後の最終工程

1. **開発資産の標準化**。公開検証、広告要求の停止条件、同意・撤回の試験、SDKマニフェストと実挙動の照合、申告・サイト更新の手順とチェックリストを再利用できる形にまとめる。アプリ固有のID、配信地域、内部資料は共通テンプレートから分離する。
2. **DangoStackへの水平展開**。現行版の広告種別・設定・同意経路・表示位置・申告を個別に再確認し、適用できる共通手順と実装を選ぶ。リワードやインタースティシャルの挙動はDangoStack用に検証し、先行確認で緊急性が判明した場合は公開後工程を待たずに別件として扱う。

公開候補は `feature/shared-apps-public` の `6632025`、公開元との差は1コミット。公開予定履歴と最終ツリーに草案・内部資料がないことを検査。DangoStackのルートポリシーと `app-ads.txt` は公開元とバイト一致。公開中の旧URLとNotionはHTTP 200。公開候補の26件のローカル参照（言語アンカーを含む）と3ページの `mailto` を検証し、WebKitで320・390・1280pxの横はみ出しなし。メール配達とPagesの公開ビルドは未確認。公開用ブランチのmainマージ、push、Pages公開は承認待ち。

## STEP03.4.3 共通開発者サイトの公開・公開後検証

開発者が `6632025` の公開を承認。リモート `main` が確認済みの `e538600` を指すこと、公開用ブランチの差分が承認済みの1コミットと許可されたファイル一覧に一致することを再確認した。`feature/shared-apps-public` をローカル `main` に早送りマージし、サイトリポジトリの `main` のみをpushした。GitHub Pages APIは `6632025283f79532052b4536d1da242b9fd1ad34` について `built`、エラーなしを返した。 [公開コミット](https://github.com/ksasaki-gh/ksasaki-gh.github.io/commit/6632025283f79532052b4536d1da242b9fd1ad34)

### 公開URL一覧

| 範囲 | 公開URL |
|---|---|
| アプリ一覧 | [KSasaki Apps](https://ksasaki-gh.github.io/) |
| DangoStack | [紹介](https://ksasaki-gh.github.io/dangostack/) ／ [プライバシーポリシー案内](https://ksasaki-gh.github.io/dangostack/privacy.html) ／ [サポート案内](https://ksasaki-gh.github.io/dangostack/support.html) |
| DangoStack 既存URL | [プライバシーポリシー](https://ksasaki-gh.github.io/privacy.html) ／ [サポート](https://ksasaki-gh.github.io/support.html) |
| プレくじ | [紹介](https://ksasaki-gh.github.io/prekuji/) ／ [Ver.1.1 日英ポリシー](https://ksasaki-gh.github.io/prekuji/privacy.html) ／ [日英サポート](https://ksasaki-gh.github.io/prekuji/support.html) |
| 広告販売者情報 | [app-ads.txt](https://ksasaki-gh.github.io/app-ads.txt) |

### 検証と引継ぎ

- 表の全URLと共通CSSをクエリパラメータなしで取得し、HTTP 200と承認コミットのバイト一致を確認。旧 `privacy.html` と `app-ads.txt` はさらに公開前の `e538600` とバイト単位で一致。DangoStackのアプリ別案内は既存URLを指す。
- DangoStackの旧サポートの2リンクと、プレくじのポリシー・サポートの全メールリンクの宛先は `mailto:support@ksappworks.com`。メールのテスト送信と配達の確認は開発者が別途実施する。
- GitHubの公開ツリーと公開前からの比較に、承認済みの1コミットと公開ファイルだけが含まれることを確認。`/_drafts/prekuji-privacy-v1.2.md` と `/Docs/update_plan_v1.2.md` は公開環境でHTTP 404。元の `feature/shared-apps-site`（`0b3c252`）とその履歴はローカルに保持し、作業ブランチはpushしていない。
- 日英の広告ポリシー草案は、Git管理外かつ一時領域外のローカル専用 `~/Library/Application Support/KSasaki Apps/Prekuji/Private/prekuji-privacy-v1.2.md` に保存。原文とバイト一致し、ディレクトリの権限は700、ファイルは600。別端末・バックアップへの保管は未確認。
- App Store ConnectのURL照合・切替、DangoStackの広告同意経路の先行確認、本番広告のプライバシー判定を引き継ぐ。App Store Connect、AdMob、Notion、アプリ本体の変更、本番広告の有効化、プレくじの開発ブランチのpush・マージは実施していない。

## STEP03.7.1 広告・同意検証の準備と文案レビュー

本番広告を無効のまま実施。開発者表記は **KSasaki Apps**、問い合わせ先は **support@ksappworks.com**。

### STEP03.5・STEP03.6の実施記録

| 工程 | 開発者報告 | 画面照合・残件 |
|---|---|---|
| STEP03.5 App Store Connect | Ver.1.2を作成し、プライバシーポリシー、サポート、マーケティングの3 URLをGitHub Pagesに変更済み。候補はSTEP03.4.3で公開した `/prekuji/privacy.html`、`/prekuji/support.html`、`/prekuji/`。 | スクリーンショット未提供。入力されたURLの全文、言語別設定、保存状態、公開ストアへの反映は未確認。Ver.1.1向けの公開ポリシー本文は維持。 |
| STEP03.6 AdMob | 欧州 `Prekuji_European_Consent` と米国 `Prekuji_US_State_Privacy` を設定し、下書き運用。IDFA説明メッセージは作成しない。 | スクリーンショット未提供。アプリ割当、言語・地域・選択肢、下書き状態、IDFAメッセージの一覧、アカウント共通設定の実値は未確認。公開が必要な試験は保留。 |

### 広告配信・追跡と未成年者保護

- `npa=1` とパブリッシャーのパーソナライズ無効化は非パーソナライズを要求する。Googleはこの方式でも頻度制御や集計に識別子を使う場合があると説明している。制限付き広告（LTD）はローカル識別子に頼る機能を抑制する別方式で、`npa=1` やATTなしだけではLTDを強制できない。LTDでも配信のためにIPアドレスを使い、プログラマティック制限付き広告を有効にすると不正トラフィック対策のCookie・ローカル保存が使われ得る。 [Googleの広告配信モード](https://developers.google.com/admob/ios/privacy/ad-serving-modes) [Googleの制限付き広告](https://support.google.com/admob/answer/10105530)
- ATTを要求せず、IDFA取得処理とIDFA説明メッセージを追加しない。Publisher first-party IDの無効化は、その識別子の利用を抑える設定。Appleの追跡定義はIDFAの有無で決まらず、第三者データと端末・利用者を広告ターゲティング／測定のために結び付けることやデータブローカーへの共有を含む。SDK 13.0.0の同梱マニフェストの端末ID追跡宣言は特定の要求での実測結果ではなく、改変・削除しない。 [Googleのプライバシー設定](https://developers.google.com/admob/ios/privacy/strategies) [Appleの追跡定義](https://developer.apple.com/app-store/app-privacy-details/)
- 追跡なしでの配信可否は未確認。国・メッセージ・配信モード・パートナーの実設定を確認し、広告要求とレスポンス、識別子、ローカル保存、同意シグナルをテスト端末で照合する。提供元によるデータの結合や広告測定への再利用は端末観測だけでは判断できないため、提供元資料と適用条件も確認する。合致する根拠が得られなければ本番配信を無効のままとする。
- **4+はコンテンツ区分**。利用者全員が4歳以上、成人、または児童を主対象とするという判定には使えない。現状のTFUAは年齢を取得せず全員に適用し、成人の同意フォームや広告の配信機会にも影響する。TFUAはUMPと広告SDKに個別に渡し、広告上限Gとメディエーション不使用を維持。 [Appleの年齢区分設定](https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating) [GoogleのTFUAガイド](https://developers.google.com/admob/ios/privacy/gdpr)
- **本番方針の提案**。対象ユーザーと配信地域を開発者が確定するまでは、全員TFUAと本番停止を維持する。児童・対象年齢不明の利用者への配信は停止を優先し、成人に配信する案は年齢の扱い、地域要件、追跡なしの根拠および同意の検証を確定してから別途承認する。児童を主な対象とする場合はKids Category、地域の法令とGoogleの子ども向け設定を個別に確認し、TFUAとG上限だけで適合を判定しない。 [Apple App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) [Googleの広告ターゲティング設定](https://developers.google.com/admob/ios/targeting)

### Debug専用の検証構成

- Debugの `ADMOB_DEBUG_APP_ID` をXcodeのDebug限定設定、またはDebugビルド時の上書きでプレくじ固有の **アプリID（区切りは `~`）** に指定する。出荷設定や本番バナーIDには設定しない。固有IDは提示資料から確認できなかったため、今回の実行は既定のGoogleサンプルApp ID。DebugのバナーはApp IDにかかわらずGoogle公式 `ca-app-pub-3940256099942544/2435281174` に固定。 [Googleの公式テスト広告](https://developers.google.com/admob/ios/test-ads)
- XcodeのDebug実行引数は `--ump-adult` または `--ump-under-age`、地域は `--ump-eea` / `--ump-regulated-us` / `--ump-other` のいずれか。未指定または年齢引数が両方ある場合は同意年齢未満の扱い。初回相当のみ `--ump-reset` を指定し、再起動・拒否・撤回の永続性確認では外す。 `--simulate-ump-update-failure` は同意情報の通信失敗を模擬する。
- 実機はSDKが案内するテストIDを、Xcode実行スキームのローカル環境変数 `PREKUJI_UMP_TEST_DEVICE_IDS` と `PREKUJI_ADMOB_TEST_DEVICE_IDS` にそれぞれカンマ区切りで指定する。値をGitに保存しない。シミュレーターはGoogleがテスト端末として扱う。地域指定、リセット、ID環境変数、年齢切替と失敗注入は `#if DEBUG` 内。Releaseは従来どおりTFUA有効、承認フラグ `NO`、本番バナーID空欄。 [GoogleのUMPテスト手順](https://developers.google.com/admob/ios/privacy)
- Debug・Releaseのビルド成功。Release成果物にテスト引数・環境変数名・ATT目的文字列がなく、最低OS 17.0、`NO`・本番ID空欄を確認。実効ビルド設定で `ADMOB_DEBUG_APP_ID` の上書きがReleaseの `ADMOB_APP_ID` に反映されないことを検査した。

### 検証計画

| ケース | 操作・判定 |
|---|---|
| 成人の初回・地域差 | 固有IDのDebugを使い、EEA/英国/スイス相当・米国規制州・その他の初回を分離。地域指定はテスト端末に限定し、必要な地域でフォームの言語、選択肢、パートナー、設定入口、IDFA説明なしを照合。 |
| 同意・拒否 | 同意と拒否を別々に実施。選択した目的・ベンダーのシグナル、広告要求の有無と配信モードを記録。 `canRequestAds` や `obtained` を肯定的な同意の証拠にしない。拒否後も制限付き配信の適格性が残る場合、意図した停止方針を満たすか別に判定する。 |
| 撤回・再起動 | 設定入口から変更し、直後にバナーが消えて現起動中に再要求されないことを確認。リセットせず再起動して選択の永続性と要求の有無を照合する。再起動後の停止が必要なのにUMP状態だけでは判別できない場合は、本番前にアプリ側の明示的停止方法を設計する。 |
| 同意年齢未満 | 成人と別に初回相当から実施。UMPと広告要求の両方の年齢信号、フォーム抑制、非パーソナライズ・G上限、IDFA要求なし、通常機能への影響なしを確認する。 |
| 失敗・既存同意の失効 | 初回と選択保存後それぞれで、模擬エラーと実回線切断を検証。更新失敗時に広告を要求せず、抽選・履歴・QRが使えること、復旧後に最新状態を使うことを確認する。 |

GoogleサンプルApp IDでの動作確認では、iOS 17.5の成人・EEA・リセット指定で「Publisher Test Ads」の同意フォームを画面確認した。iOS 26.4の同意年齢未満・米国規制州・リセット指定では `notRequired`、プライバシー設定入口不要となり、公式テストバナーを受信した。同OSの通信失敗模擬では `unknown`、広告要求不可で、バナー受信なし。デモフォームで選択操作は行っていない。

固有IDでの下書きメッセージの表示、実際の同意・拒否・撤回、再起動後の選択反映、実回線切断、Release本番構成は未検証。メッセージ公開が必要な項目は開発者の別途承認まで保留。

### 欧州プレビューの「パーソナライズ広告」「211社」の照合方法

1. 開発者が `Prekuji_European_Consent` の割当先App ID、地域・言語、全画面の文言と拒否／選択肢、パートナーの実一覧をプレビューで照合し、証拠をローカル管理する。今回、画面・社数の実値は未確認。
2. 「Privacy & messaging → European regulations → Settings」のパートナーが一般的なセットの自動追加か手動選択かを確認する。Googleの説明ではパートナー一覧は同意画面を構成し、新しいメッセージにも影響する。件数はメッセージで選択対象となる候補数で、特定のリクエストでの送信先や配信を証明しない。AdMob／Ad Manager側の共通設定とDangoStack等への適用範囲を先に確認し、今回は変更しない。 [Googleの欧州向け広告パートナー設定](https://support.google.com/admob/answer/10113004)
3. プレビューにパーソナライズ広告の目的がある場合は、アプリの `npa=1`、管理画面の配信モード・パートナー構成、LTDおよびプログラマティックLTDの扱いと並べて表示・配信の整合を確認する。説明対象と実際に許容する処理が揃わない場合は本番化を保留する。

### 日英ポリシーとアプリ内導線

ローカル専用保管先の日英草案をレビューした。公開済みのVer.1.1日英ページは、端末内での抽選・履歴、QRとカメラ、Ver.1.1の広告・解析なし、KSasaki Appsと共通窓口を説明する。この説明をVer.1.1利用者向けに維持する。テスト開始前に提示可能なのは、テスト対象者への限定配布資料でのGoogle AdMob・UMPの利用目的、テスト広告のみ、ATT要求なし、地域／年齢の模擬設定、広告SDKへ抽選入力やQR内容を渡さないこと。収集項目の確定、追跡・関連付けの判定、保存期間、提供先、児童保護、地域別の権利や恒久的な撤回手順は本番構成の確認まで保留し、草案は公開元へ移さない。 [現行Ver.1.1の日英ポリシー](https://ksasaki-gh.github.io/prekuji/privacy.html)

アプリのSwiftソースを確認し、現状は常設のプライバシーポリシーリンクを確認できなかった。ホームの「広告のプライバシー設定」はUMPフォーム用で、ポリシー本文への導線とは別。Appleの審査基準は、App Store Connectのメタデータに加え、アプリ内の見つけやすい場所にもポリシーリンクを求めている。次の承認事項として、広告表示・同意状態に依存しない常設リンクを追加する。今回は現状確認のみ。 [Apple App Review Guidelines 5.1.1(i)](https://developer.apple.com/app-store/review/guidelines/#data-collection-and-storage)

開発者判断が必要なのは、固有App IDの提供、対象年齢と地域方針、共通アカウント設定の変更範囲、メッセージを使う試験への承認、本番前のアプリ内リンク追加。本番広告、管理画面、公開サイト、DangoStackは変更しない。

## STEP03.7.2 プライバシーポリシーの公開準備とアプリ内導線

### 実装と構成

- `GiftExchange.xcodeproj/project.pbxproj` のDebug限定 `ADMOB_DEBUG_APP_ID` に、開発者がAdMob登録値として提示した `ca-app-pub-6111412400436223~8066663323` を設定した。Debugのビルド済みInfo.plistと提示値は完全一致。AdMob管理画面の登録行、プラットフォーム、メッセージの割当は独立に照合していない。
- Debugのホーム用広告ユニットはGoogle公式の固定テストID `ca-app-pub-3940256099942544/2435281174`。コードでは共通デモID部分とスロット番号を組み立てる。Releaseは本番プライバシー承認フラグが `NO`、バナーIDは空欄。提示された本番ユニットIDは設定しない。 [Google公式テスト広告](https://developers.google.com/admob/ios/test-ads)
- `GiftExchange/ContentView.swift` のホームに常設の「プライバシーポリシー」を追加。広告状態に依存せず、[現行の日英ポリシー](https://ksasaki-gh.github.io/prekuji/privacy.html) を標準ブラウザで開く。「広告のプライバシー設定」は従来のUMP用導線。 [Apple App Review Guidelines 5.1.1(i)](https://developer.apple.com/app-store/review/guidelines/#data-collection-and-storage)

### 一般利用者向け・年齢入力なしの評価

- 4+はAppleのコンテンツ年齢区分。実際の対象層や個々の利用者の年齢は、この区分や一般向けの設計からは判断できない。年齢入力なしの方針を優先し、広告を有効にしない状態で維持する。児童も対象となる場合や法域で年齢別の処理が必要な場合は、対象層・地域と適用条件を確認し、必要な保護を確実に適用できるまで地域または広告配信を制限する。 [Appleの年齢区分設定](https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating) [Kids Categoryと児童データの基準](https://developer.apple.com/app-store/review/guidelines/)
- 採用済みのMobile Ads 13.0.0とUMP 3.1.0の同梱ヘッダーを照合。Mobile Ads側は `RequestConfiguration.tagForUnderAgeOfConsent` と `tagForChildDirectedTreatment` が `NSNumber?`。値なしは年齢信号未指定で、成人と確認したことにはならない。TFCDは児童向け取扱いの別設定。Googleの最新版で案内されるAPIを使う際も、採用版で利用できることを確認する。UMP側の `RequestParameters.isTaggedForUnderAgeOfConsent` はBool。TFUAを両SDKへ個別に渡す現行動作とReleaseで全利用者をTFUA扱いする措置を維持した。Googleによれば、UMPでTFUAを設定すると欧州規制メッセージが抑止され、UMPはその信号を広告リクエストへ転送しない。全員TFUAのままでは成人にも欧州向けフォームが出ず、通常の成人フローや配信機会に影響する。 [Googleの年齢設定と広告ターゲティング](https://developers.google.com/admob/ios/targeting) [Googleの欧州規制とTFUA](https://developers.google.com/admob/ios/privacy/gdpr)
- EEA・英国・スイスの同意フローと米国対象州の拒否・撤回を別々に検証する。対象州・対象地域、メッセージ設定、同意やオプトアウトの広告リクエストへの反映を照合する。 `canRequestAds` はリクエスト可否の値で、許諾の種類や肯定的な同意を証明しない。非パーソナライズ指定、ATT要求なし、Publisher first-party ID無効化のみではAppleの定義する追跡がないと確認できない。SDK同梱の追跡宣言と、構成ごとの実測・提供元による処理を分けて評価する。 [Googleの米国州向け手順](https://developers.google.com/admob/ios/privacy/us-states) [Googleの配信モード](https://developers.google.com/admob/ios/privacy/ad-serving-modes) [Appleの追跡定義](https://developer.apple.com/app-store/app-privacy-details/)

### 検証結果

| 項目 | 結果 | 証拠・範囲 |
|---|---|---|
| Debug・Releaseビルド | PASS | DebugはiOS Simulator用、ReleaseはiOS用の署名なしビルド。両成果物の最低対応OSは17.0。 |
| Releaseへのテスト設定非混入 | PASS | ReleaseのInfo.plistと実行バイナリを照合。固有Debug App ID、UMP成人・リセット・通信エラー模擬、テスト端末設定の文字列なし。Releaseは従来のサンプルApp ID、本番承認フラグ `NO`、バナーID空欄。両成果物に提示された本番広告ユニットIDとATT説明キーなし。 |
| iOS 17.5の表示・遷移、公式テストバナー | PASS | iPhone 15隔離Debug環境。固有App ID、同意年齢未満・その他地域・リセットで起動。履歴、リンク、バナーの「Test mode」を確認。リンクのタップでSafariが既存URLを開き、Ver.1.1向けの日英ページを表示した。 |
| iOS 26.4の広告同意更新失敗時のホーム・履歴 | PASS | iPhone 17 Pro隔離Debug環境。UMP更新エラーを模擬。バナーなしで常設リンクと保存済み履歴を表示し、3人のグループ詳細と全員結果一覧を開けた。実回線切断、Release起動、QRカメラや抽選全フローの再試験は未実施。 |
| 既存データと抽選・QR | PASS（差分レビュー） | 変更はホームのリンクとDebugのApp ID。SwiftData、QR、抽選ロジック、保存経路、SDKの依存関係には差分なし。 |
| 固有App IDでの欧州・米国メッセージ、拒否・撤回の永続性、追跡なし | 未確認 | 下書きメッセージの公開を必要とする試験は保留。実データの送信先、サーバー側の利用、関連付け・追跡の有無は今回の画面確認からは判断できない。 |

iOS 26.4のホーム画像は作業成果物 `Prekuji-0372-privacy-link.png`。iOS 17.0〜17.4の直接実行は引き続き未確認。

### 日英の公開候補と公開判断

既存の非公開草案をもとに、Gitと公開サイトの外にある `~/Library/Application Support/KSasaki Apps/Prekuji/Private/prekuji-privacy-publication-candidate.md` に日英全文を保存した。ファイル権限600で、旧草案も保持。公開版Ver.1.1の広告・外部解析なしの説明と、Ver.1.2検証版のAdMob・UMPの目的を版別に明示した。同一URLでの適用を想定する。端末内の履歴と削除、利用者が共有したQR、第三者のGoogleによる処理の可能性と保存期間の基準、選択の変更、問い合わせ先を記載。確認できたアプリ内の処理と、Google資料に基づくSDKの処理可能性を分けた。 [Google SDKのデータ開示](https://developers.google.com/admob/ios/privacy/data-disclosure) [Googleのデータ利用](https://policies.google.com/technologies/partner-sites?hl=ja) [Googleの保持基準](https://policies.google.com/technologies/retention?hl=ja)

候補は承認用。公開前に適用日と対象ビルド、問い合わせデータの保管・削除方針、対象地域で必要な権利・提供先の開示を確定する。地域別フォームの表示・拒否・撤回・再起動後の反映、提供先と実際のSDKデータ処理、年齢不明の利用者への保護、App Store Connectのプライバシー申告との整合は広告本番化の判断に残す。追跡なしの根拠が得られるまで本番広告を停止する。公開サイト、AdMob、App Store Connect、DangoStackの変更は今回の対象外。

## STEP03.7.4 プレくじプライバシーポリシーの修正・公開

STEP03.7.3の指摘反映と公開を開発者が承認。非公開の日英候補をもとに、公開版Ver.1.1と公式テスト広告・同意管理を検証するVer.1.2検証版を区別した。運営者はKSasaki Apps、問い合わせ先は `support@ksappworks.com`。改定日は公開日と同じ **2026年12月29日（JST）**。対象ページは [プレくじ プライバシーポリシー](https://ksasaki-gh.github.io/prekuji/privacy.html)。

### 公開内容と検証結果

- 抽選データとQR内容を開発者のサーバーおよび広告サービスへ送信しない旨を日英で明記した。Googleへ送信され得る情報として、端末識別子、IPアドレスとIP由来のおおよその位置、広告・アプリの表示や操作、パフォーマンス・診断情報を記載した。採用版の同梱マニフェストを照合し、Mobile Ads 13.0.0では上記データ種別と端末IDの追跡宣言、UMP 3.1.0では概略位置、パフォーマンス、操作情報の宣言を確認。IP由来の概略位置や処理目的は公式資料を参照した。公開中のGoogle開示ガイドは13.12.0を対象としており、マニフェストと公式資料の記載は検証環境での送信実測とは区別した。 [Google SDKのデータ開示](https://developers.google.com/admob/ios/privacy/data-disclosure) [Appleの追跡定義とプライバシー申告](https://developer.apple.com/app-store/app-privacy-details/)
- Googleへの提供可能性、Googleのデータ利用と保存基準への日英リンク、利用可能な場合のUMP設定入口、問い合わせによる権利行使の窓口を記載した。EEA・英国・スイスでの同意と撤回、米国対象州での選択と広告処理への反映を確認対象とした。固有App IDでの地域別・下書きメッセージの実動作は未確認であり、公開文は本番広告停止中の検証版の説明に限定した。 [Googleの欧州向けガイド](https://developers.google.com/admob/ios/privacy/gdpr) [Googleの米国州向けガイド](https://developers.google.com/admob/ios/privacy/us-states)
- サイトのローカル・リモートmainは公開直前まで `6632025` で一致。公開用ブランチ `feature/prekuji-privacy-publication` で `prekuji/privacy.html` のみをコミットし、mainに早送りマージしてサイトのmainのみpushした。Pages APIは新コミット `5fa7adf0d76df6daa3f2e03f7b5baca7875e3904` を `built`、エラーなしと返した（更新時刻 2026年12月29日 02:17:59 JST）。 [サイト公開コミット](https://github.com/ksasaki-gh/ksasaki-gh.github.io/commit/5fa7adf0d76df6daa3f2e03f7b5baca7875e3904)
- 公開前はWebKitの320、390、1280pxで日英セクションと横はみ出しのないことを確認。CSS、サイトとアプリ案内、サポートへのリンク、日英アンカー、日英とも `mailto:support@ksappworks.com` を確認。Googleの4リンクと既存NotionリンクはHTTP 200。メールは送信していない。
- 公開後は対象URLがHTTP 200、本文がコミットとバイト一致し、改定日も一致。トップ、プレくじとDangoStackの紹介・サポート・ポリシー、旧URL、共通CSS、`app-ads.txt` を照合した。DangoStack関連ページと `app-ads.txt` は公開前の内容と同一。公開Gitツリーと差分履歴は承認済みの1ファイル・1コミットだけが追加され、非公開候補や内部文書を含まない。既知の草案・文書URLもHTTP 404。公開用以外のサイトブランチとプレくじブランチはpush・マージしていない。

### 問い合わせ情報の削除運用

1. 返信先メールアドレス、記載された氏名、本文・添付は、返信、原因調査、対応経緯の確認に使用する。対応完了の目安は解決時の最終返信日とし、不明瞭な場合はメールのラベル等で完了を識別する。専用台帳や日次確認は設けない。
2. 運営者が月1回程度を目安に確認する。対応完了から原則1年間を保存の目安とし、その前でも利用目的上不要になったメール・添付は削除する。受信、送信済み、アーカイブ、ごみ箱、別に保存した添付など、自分で管理できる複製を対象とする。削除した情報をバックアップから復元した場合は、必要性を再確認し、不要なものを再度削除する。
3. 法令対応・紛争対応等で保存が必要な案件は必要な項目と期間に限って保持し、月次確認で継続の必要性を見直す。削除依頼は `support@ksappworks.com` で受け付け、対象を特定して、管理できる範囲と保存例外を確認する。
4. メール提供元のバックアップの保持期間・完全消去条件は未確認。日付を指定した完全消去は保証せず、公開本文は運営者が管理できる範囲の削除と提供元が管理するバックアップを区別する。提供元仕様の確認は残件。メールアカウント設定や実際の利用者メールは今回変更していない。

### 本番化前の残件

本番広告は無効、AdMobの同意メッセージは下書きのまま。固有App IDで地域別のメッセージと拒否・撤回・再起動時の反映を確認し、提供先・送信項目・保存基準・追跡の該当性、年齢不明の利用者の扱いを確定したうえで、地域別開示とApp Store Connect申告を調整する。追跡なしを裏付けられない間は本番広告を停止する。本番向けのポリシー最終化は別工程。App Store Connect、AdMob、Notion、DangoStack、製品コードは変更していない。

### STEP03.7.4 追加対応　旧Notionへの案内を削除

2026年12月29日（JST）、プレくじの `prekuji/privacy.html` から「従来の掲載先 / Previous policy location」欄と旧Notionへのリンクを削除した。公開前に差分が同セクションの4行削除のみで、日英本文、改定日、問い合わせ先を含む他の内容がバイト単位で同一であることを確認。サイトのmainに早送りマージし、mainのみpushした。Pagesはコミット `6ce3a8be13b77f652790a24f419fdd445b642939` を `built` と返した（09:47:33 JST）。公開後のページはHTTP 200でコミットとバイト一致。DangoStackの紹介・ポリシー・サポート、従来のルートURL、`app-ads.txt` も公開前とバイト一致した。旧Notionページは変更・削除せず、問い合わせ先の変更と移行案内の追加は開発者が手動で行う。 [公開ポリシー](https://ksasaki-gh.github.io/prekuji/privacy.html) [サイト公開コミット](https://github.com/ksasaki-gh/ksasaki-gh.github.io/commit/6ce3a8be13b77f652790a24f419fdd445b642939)

## STEP03.7.6 固有App IDによる同意管理・広告動作検証

### 対象・変更と証拠の範囲

開発者報告として、日英ポリシーの公開、旧Notionの問い合わせ先・移行案内の更新、`Prekuji_European_Consent` と `Prekuji_US_State_Privacy` の公開を記録する。本試験では固有App IDの応答と実際に表示されたフォームを確認した。AdMob管理画面でのメッセージ名、割当、国・州別設定と公開状態の照合は未実施。

固有App ID `ca-app-pub-6111412400436223~8066663323`、固定のGoogle公式テストユニット `ca-app-pub-3940256099942544/2435281174`、Mobile Ads 13.0.0、UMP 3.1.0。iOS 17.5のiPhone 15とiOS 26.4のiPhone 17 Proに、別Bundle IDのDebugアプリをインストールして使用した。 `GiftExchange/Advertising/HomeAdBanner.swift` にDebug限定の診断を追加。Mobile Ads開始時の設定、公式バナーをSDKに渡す直前、広告プライバシー設定を閉じた時点を区別する。識別子、広告・同意信号の生値、通信本文、参加者情報は出力しない。アプリの広告判定、本番の年齢保護、ATT、SDK構成は維持した。

### 検証結果

| 項目 | 結果 | 実測と判断 |
|---|---|---|
| 欧州・成人 | PASS | iOS 26.4で初回フォームが表示され、「同意」「同意しない」「オプションを管理」を操作できた。同意後も、別試行で初回から拒否した後も、`obtained`、`canRequestAds=true` となり公式テストバナーを要求・受信した。 |
| 欧州・同意撤回 | PASS | 同意後にホームの広告プライバシー設定で「同意しない」を選択。バナーは消え、同一起動中に新規のバナー要求ログなし。リセットなしで再起動すると初回フォームは再表示されず、端末上のTCF目的別同意フラグに許可がないことを、フラグ列を出力せず確認した。その再起動ではSDKへ公式テストバナーを再要求し、受信した。 |
| 米国規制州・成人 | PASS | iOS 17.5と26.4で設定入口・英語フォームを確認。iOS 26.4で「Don't sell or share my data」を保存し、同一起動中にバナーが消えた。リセットなしで再起動した際は公式テスト広告を再要求・受信した。設定を開くとオプトアウトが選択済み。端末のGPP信号は存在のみ確認した。 |
| 対象地域外・成人と同意年齢未満 | PASS | iOS 17.5でフォームや設定入口の要求なし。いずれも公式テストバナーを受信。設定ログで成人と同意年齢未満の信号を区別した。 |
| 欧州・米国の同意年齢未満 | PASS（フォーム抑止と設定） | iOS 17.5で初回フォーム・設定入口は表示されず、TFUAをUMPとMobile Adsの両方に指定した状態で公式テスト広告を受信。SDKのサーバー側での保護や利用者の実年齢は未確認。 |
| UMP更新・広告取得失敗の模擬 | PASS | `--simulate-ump-update-failure` は既存の保存済み欧州拒否選択をリセットせずに起動した場合も、更新エラーで広告SDKの開始・バナー要求なし。iOS 26.4で履歴と全員結果一覧を開けた。iOS 17.5で `--simulate-ad-load-failure` はバナー非表示・SDKへのバナー要求前に終了。実回線切断やSDKが通信中に返すエラーとは区別する。 |
| ホーム以外の広告と既存機能 | PASS | 今回、ホームの公式テストバナーと、遷移完了後のグループ詳細で広告がないことを確認。グループ作成、参加者入力、抽選詳細、参加者・幹事の結果、QR表示・読み取りの広告なしはSTEP03.2を再利用。保存済み履歴は今回も確認。 |
| フォーム文言と広告の運用方針 | FAIL（本番化前の整合確認） | 欧州の表示は「GiftExchange」「パーソナライズ広告およびコンテンツ」「211社」で、第三者ベンダー一覧を開けた。米国フォームは販売・共有を許可すると興味に基づく広告が表示されるという説明。アプリは `npa=1` とパブリッシャーのパーソナライズ無効化を指定している。公開前に表示目的、パートナー範囲と配信設定の整合が必要。211社はフォーム上の掲載数で、通信先を実測した数ではない。 |
| ポリシーリンク | PASS（アプリ）／未確認（フォーム内） | ホームの常設ポリシーリンクと広告設定入口が別であることを確認。ホームからSafariで公開ポリシーが開く証拠はSTEP03.7.2を再利用し、現行URLの公開はSTEP03.7.4を参照。今回表示したUMP初期・詳細説明と米国フォームではプレくじのポリシーを開くリンクを確認できなかった。フォームの設定と掲載可否を管理画面で別途確認する。 |
| 実回線切断、実効配信モード、送信先、追跡 | 未確認 | アプリがGoogle SDKへバナー要求を渡したことと受信を確認。HTTPSの内容、GPP・TCFのサーバーへの伝達、RDP・制限付き広告の実効性、識別子・広告パートナーへの送信、Google内部での結合・保存・追跡は未確認。 |
| Debug・Releaseビルドと設定隔離 | PASS | Debugはシミュレーター用、ReleaseはiOS用署名なしビルド。両方最低iOS 17.0、広告の本番承認フラグNO、設定上の本番バナーIDは空欄、ATT説明キーなし。ReleaseのInfo.plist・実行バイナリに固有Debug App ID、公式バナーのスロット番号、Debugの地域・年齢・リセット・エラー模擬・テスト端末指定、新規診断文字列がない。現行の本番Bundle IDも維持。 |

`canRequestAds` はSDKへの広告要求可否。今回、欧州の同意・初回拒否・撤回後の再起動でいずれも真になった。肯定的な同意として取り扱わない。広告設定を開くと当該起動中だけバナーを停止する実装のため、再起動後のバナー再要求そのものは、保存された拒否やオプトアウトの消失を意味しない。 [GoogleのUMPガイド](https://developers.google.com/admob/ios/privacy) [欧州の撤回と年齢信号](https://developers.google.com/admob/ios/privacy/gdpr) [米国のGPP・RDP](https://developers.google.com/admob/ios/privacy/us-states) [Googleの配信モード](https://developers.google.com/admob/ios/privacy/ad-serving-modes)

### 再現手順と開発者の実機確認

1. XcodeのRunをDebugにし、可能なら専用の検証端末・別Bundle ID・ダミーのグループを使用する。固有App IDと、上書きしていない公式テスト広告ユニットを確認する。実機で地域指定を使う場合は、Xcodeスキームの環境変数 `PREKUJI_UMP_TEST_DEVICE_IDS` に当該検証端末のUMPテストIDを設定し、共有スキームや管理文書には含めない。
2. 欧州は `--ump-adult --ump-eea --ump-reset` で起動して同意・オプション・パートナー一覧を確認。ホームの広告設定を開き「同意しない」を選び、広告が消えることを確認する。 `--ump-reset` を外して再起動し、設定の保持と新規バナー要求を別々に確認する。初回拒否はリセットして別試行。米国は `--ump-regulated-us` でオプトアウトを保存し、同様にリセットなしで再起動する。 `--ump-other` と `--ump-under-age` を組み合わせ、対象地域外と同意年齢未満のケースを確認する。
3. 実回線の試験は初回相当と選択保存後の両方で行う。アプリを終了し、機内モードとWi-Fiオフで通信できないことを確認してから、模擬用引数なしで起動する。広告の有無、履歴・結果画面、復旧・再起動後の広告要求を確認する。必要なら検証端末の通信を開発者側で観測し、項目の種類と有無だけを記録する。識別子、同意信号の生値、ペイロード、個人情報は共有記録に残さない。
4. 証拠画像は作業成果物の `Prekuji-0376-EEA-form.png`、`Prekuji-0376-EEA-options.png`、`Prekuji-0376-EEA-withdrawn.png`、`Prekuji-0376-US-opt-out.png`。最後の画像はリセットなしで再起動して設定を開き直した時点。

### 本番有効化の判断

**保留。** 欧州・米国の公開メッセージの文言・目的、パートナー、フォーム内のポリシー導線と、本番環境で有効な制限を照合する。拒否・撤回後の広告モードを裏付けられなければ、該当条件で再起動後も広告要求を停止する設計を検討する。対象年齢・地域別保護、実通信での制限、提供先と追跡の有無を確認し、ポリシーとApp Store Connect申告への反映を判断する。本番広告は無効のまま。管理画面、App Store Connect、公開サイト、DangoStackは変更せず、push・マージ・提出は実施していない。

## STEP03.8.1 本番広告の配信条件とプライバシー整合性

### 最終判断と再利用した検証

**現行構成での本番有効化は保留。** 公式資料と採用SDKの同梱ヘッダー・マニフェスト、現行ソースを照合した。STEP03.7.6の欧州の同意・初回拒否・撤回、米国オプトアウトと再起動後の保持、対象地域外・TFUA・失敗模擬の結果は再利用し、再試験やビルドは行っていない。TCF上の目的別同意なし、GPP信号の存在、公式テスト広告の再要求・受信はそれぞれ別の証拠。 `canRequestAds` は配信要求の可否で、同意や実効配信モードを表さない。

**STEP03.7.6のフォーム判定を更新。** 欧州のパーソナライズ広告・211社、米国の販売・共有・興味に基づく広告の表示は実測どおり。標準フォーム上の目的や候補一覧と個々のリクエストへの制限は別なので、文言単独のFAILを「本番構成との整合は未確認」に変更する。欧州ではGoogleの公開仕様上、パブリッシャーのPPTがパーソナライズを拒否していれば、TCFで利用者が許可してもパーソナライズしない。211社は配信・処理候補で、全社への送信やパーソナライズ配信の証拠ではない。米国では、許可の選択がPPT/NPAを上書きしない一方、オプトアウトに伴うRDP/GPPの適用と実際の提供先の制限は別途確認が必要。フォームの説明が、実際には行わない興味ベース配信を約束したり、実際に行う共有を隠したりする場合、変更可能な文言・補足説明・配信範囲を見直す。Googleの標準機能で正確な説明ができない地域の配信は停止する。 [PPTと複数信号の優先順位](https://support.google.com/admob/answer/14323214) [欧州パートナー設定](https://support.google.com/admob/answer/10113004) [米国のRDP/GPP](https://developers.google.com/admob/ios/privacy/us-states)

### 設定が制限する範囲とバージョン差

| 設定 | 現行実装・確認した効果 | 残る論点 |
|---|---|---|
| NPAとPPT | バナーで `npa=1`、SDK開始前に `publisherPrivacyPersonalizationState = .disabled`。Googleは複数信号では最も厳しい信号を適用すると説明。 | NPAでも頻度制御・集計等で識別子を使い得る。PPT単独は第三者ベンダーによる配信・広告測定を排除せず、NPA/RDPの第三者需要への制限はGoogle需要と異なる。非メディエーションでもAdMobの第三者RTBへの送信はあり得る。 [配信モード](https://developers.google.com/admob/ios/privacy/ad-serving-modes) [PPTの制限範囲](https://support.google.com/admob/answer/14323214) [第三者RTBへのNPA/RDP](https://support.google.com/admob/answer/10833943) |
| 制限付き広告（LTD） | 現行コードにLTDの明示指定なし。GoogleはTCF等で適格な場合のLTDや、手動の `gad_has_consent_for_cookies` を案内する。LTDはローカル識別子を要する機能を制限するが、配信にはIPアドレス等を利用し得る。 | `npa=1` やTFUAはLTDの固定指定ではない。プログラマティックLTDを有効にすると不正対策のCookie・ローカル保存が使われ得る。無効にすると、現行のメディエーションなし構成で通常のプログラマティック需要をLTDに期待できず、配信なしになり得る。未検証の手動信号は追加しない。 [GoogleのLTD仕様](https://support.google.com/admob/answer/10105530) |
| ATTなしとPublisher first-party ID | ATT許可を要求せず、IDFAを読むコードなし。開始前に `setPublisherFirstPartyIDEnabled(false)`。SDKでこの発行者IDの利用を抑える公式手順と一致。 | 別の端末識別子、同意処理、測定目的のアプリ横断結合、データブローカーへの共有まで除外する設定ではない。 [GoogleのiOSプライバシー設定](https://developers.google.com/admob/ios/privacy/strategies) [Appleの追跡定義](https://developer.apple.com/app-store/app-privacy-details/) |
| TFUAと広告上限G | Releaseは年齢を入力させず全利用者にTFUA。UMP 3.1.0の `isTaggedForUnderAgeOfConsent` とMobile Ads 13.0.0の `tagForUnderAgeOfConsent` に別送。G上限を指定。Googleの旧TFUA APIは年齢に応じてパーソナライズや第三者広告ベンダーへのリクエストを抑え、UMP側では同意要求を抑制する。 | 全利用者TFUAは年齢の把握や保護者の同意の代替ではなく、成人の地域別フォームも抑制する。TFCDはCOPPAに関する児童向け処理の別指定。Gは広告内容の上限で、データ保護とは別。 [採用APIの現行リファレンス](https://developers.google.com/admob/ios/api/reference/Classes/GADRequestConfiguration.html) [UMPとTFUA](https://developers.google.com/admob/ios/privacy/gdpr) |
| SDKの版差 | 同梱ヘッダーで上記APIを確認。Mobile Adsの `ageRestrictedTreatment` は13.3.0で導入され、TFUA/TFCDが非推奨化。公式開示ガイドは13.12.0を対象とし、同版からの位置権限がある場合の概略位置収集既定値・オフ設定を13.0.0に外挿しない。IP由来の概略位置は別。UMP 3.1.0は同意同期APIを追加した版だが、本アプリは同期IDを渡していない。GoogleはGoogle UMPのTCF v2.3認証を全SDK版と説明。 | SDK更新を今回の解決策にはしない。更新する場合はマニフェスト、API・既定値、iOS最低要件、地域別信号を再確認する。 [Mobile Adsリリースノート](https://developers.google.com/admob/ios/rel-notes) [位置・年齢設定](https://developers.google.com/admob/ios/targeting) [データ開示](https://developers.google.com/admob/ios/privacy/data-disclosure) [UMPリリースノート](https://developers.google.com/admob/ios/privacy/download) [欧州メッセージのFAQ](https://support.google.com/admob/answer/10113207) |

### AdMob管理画面の確認表

以下は開発者による読み取り確認用。実アカウントの値は未取得。変更可否は対象アプリと設定範囲を画面で特定してから判断する。 **共通設定はこの工程で変更しない。** 旧来の欧州「Choosing the type of ad you want to show」は廃止済みと公式の更新履歴にあり、旧ヘルプの説明を現行トグルとして扱わない。 [Privacy & messagingの設定範囲](https://support.google.com/admob/answer/10107561) [旧広告タイプ設定の廃止](https://support.google.com/admob/answer/16368266)

| 画面・対象 | 開発者が記録する確認値 | 変更が必要になる条件・DangoStackへの影響 |
|---|---|---|
| Apps → プレくじ → App settings / Ad units、Policy center | App IDが承認済みの固有IDでiOSのプレくじに一致。正しいApp Store掲載先とホーム用バナーの割当、アプリの承認状態、ポリシー・規制の指摘を記録。Mediationで当該バナーがグループに割り当てられていないことを確認。 | 誤登録や想定外の需要構成はプレくじ側で修正候補。管理対象が共通のグループならDangoStackも影響し得る。 [アプリ準備状況](https://support.google.com/admob/answer/10564477) [ポリシーセンター](https://support.google.com/admob/answer/15697162) |
| Privacy & messaging → European regulations → Manage → `Prekuji_European_Consent` | 公開状態、Select appsでプレくじのみ、EEA・英国・スイスか全世界、言語、初回の拒否・管理選択肢、アプリ名、アプリ行の Privacy policy URL が `https://ksasaki-gh.github.io/prekuji/privacy.html`、Learn moreから開けること。 | 誤設定時はプレくじだけのメッセージ・アプリ行で修正案。共有メッセージの編集前に割当一覧を確認。URLの変更は当該アプリの既存メッセージにも適用。 [欧州メッセージ](https://support.google.com/admob/answer/10113207) [ポリシーURLの位置](https://support.google.com/admob/answer/10113106) |
| Privacy & messaging → European regulations → Settings | Review your ad partnersで共通セットの自動追加、実一覧、Ad Manager連携、RTBクリエイティブの同意確認項目が表示されるかを記録。Consent syncingの共有グループに両アプリがいないこと、Maximize message coverageの現値も確認。 | 211社だから変更する必要はない。配信に使う範囲の最小化が必要なら、プレくじへの限定可否を先に確認。パートナー一覧・再同意・アカウントのメッセージ対象拡大はDangoStackの表示や需要にも影響し得る。共有グループやアプリ横断同意IDは使わない。アプリ単位のフォールバックは公式には対象広告形式に制約があるため、ホームバナーの代替にしない。 [パートナー設定](https://support.google.com/admob/answer/10113004) [同意同期](https://support.google.com/admob/answer/16472823) [メッセージ対象拡大](https://support.google.com/admob/answer/17198583) |
| Privacy & messaging → US state regulations → Manage / Settings | 公開 `Prekuji_US_State_Privacy` の割当・対象州（対応州すべてか個別）・既定言語と英語文言・選択肢を記録。Settingsで Review your ad partners、アカウントのRDP項目が表示される場合は現値を記録。保存済みGPPが現行構成で広告制限に反映される根拠を確認。 | 自動で州を追加する選択にも運用範囲の承認が必要。共通RDP・パートナーの変更はDangoStackの米国需要にも影響し得る。アプリ別に必要なら、事前承認後に個別リクエストでのRDPを評価。RDPを理由に第三者提供がないとは記載しない。 [米国のメッセージ設定](https://support.google.com/admob/answer/10860309) [RDP適用範囲](https://support.google.com/admob/answer/14125907) |
| Settings → Account information → Programmatic limited ads | 有効／無効とAd Manager併用の有無。未同意時に不正対策のローカル保存を許容する設計かを記録。 | 現在の提案では当該保存を正当化できない間、プログラマティックLTDを前提に配信しない。公式にアカウント設定であり、無効化はDangoStack等の需要にも影響し得る。必要なら共通値の変更よりプレくじ側での広告停止を優先。 [設定経路と作用](https://support.google.com/admob/answer/10105530) |
| Identity controls / Publisher data、Apps → プレくじ → Blocking controls | first-party IDの利用・共有・パーソナライズ、アプリ分析連携等の適用範囲を記録し、SDKでの無効化と照合。ヘルプで案内する画面名称・アカウントの設定範囲を実画面で確認。 Blocking controls → Manage Ad content ratingではプレくじの実効上限G。 | first-party IDのためだけに共通設定を変える必要なし。SDKのアプリ側制御を優先。広告内容上限の変更が必要ならプレくじ個別で行う案。アカウント既定値の変更はDangoStack等に影響し得る。 [first-party ID](https://support.google.com/admob/answer/14199649) [アプリごとの上限](https://support.google.com/admob/answer/7562142) |
| Reports → Ads Activity、Policy center | App／Ad unitで絞り、利用可能ならServing restriction、国、Identityの区分と規制警告を確認。Ad Inspectorでは対象経路の信号の有無を確認し、生値を保存・共有しない。 | レポートにデータのない状態は追跡なしの裏付けにならない。集計は補助証拠。本番広告が無効な間は本番表示を試験しない。 [LTDレポート](https://support.google.com/admob/answer/10105530) [広告のプライバシー信号確認](https://developers.google.com/admob/ios/ad-inspector/troubleshoot-privacy-settings) |

### 年齢・追跡の判断と本番候補

- **運用方針として決められること**。一般向け、年齢入力なし。年齢不明を成人と扱わない。4+はコンテンツ区分で、実年齢やKids Categoryの判定とは別。実際の対象層・宣伝内容・配信地域の評価を記録し、未成年・年齢不明にも許容できる処理を裏付けるまではその利用者への広告を停止する。既存の全員TFUAとG上限を維持する。本番で全年齢に広告を出せるかは未決。iOSの年齢範囲APIを将来評価しても、iOS 17や共有拒否・不明時の扱いが必要で、現行の年齢入力なし方針では必須化しない。 [Appleの年齢区分](https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating) [Appleの年齢保証手段](https://developer.apple.com/support/age-assurance)
- **現行構成の証拠不足**。Appleの追跡は、アプリ由来の利用者・端末データを他社由来データと広告のターゲティング／測定目的で結び付けることや、データブローカーへの共有が該当する。App Tracking Transparencyを使わないこと、NPA/PPT、first-party ID無効、TFUAおよびテストバナーの受信は追跡を抑える材料だが、採用版には端末IDの追跡用途宣言があり、今回の設定・地域・需要経路での無効化を説明する提供元資料が不足する。追跡が発生したとは判定していない。Google内部の全処理を実測する必要があるという意味ではなく、**特定構成を対象にした公式な仕様・契約上の裏付けと、実装・管理設定がその構成に一致する証拠が揃っていない**。 [Appleの追跡定義](https://developer.apple.com/app-store/app-privacy-details/) [GoogleのRDPの契約範囲](https://business.safety.google/rdp/) [AppleのInstrumentsによる補助確認](https://developer.apple.com/documentation/xcode/detecting-when-your-app-contacts-domains-that-may-be-profiling-users/)
- **条件付きの候補**。ATTなし、NPA/PPT、publisher ID無効、G、メディエーション・同意同期なしを維持し、Googleと必要な提供先が追跡に該当する結合・共有をしないと裏付けられた地域・年齢処理・需要経路に限定したコンテキスト広告。RDPやLTDを採る場合も該当する需要経路とデータ利用条件を明示する。証拠がない経路、地域不明・年齢保護不能時、同意更新・整合判定に失敗した場合は広告要求を開始しない。拒否／撤回を跨いだ再起動でも、許容される制限付き経路が確認できない場合は広告を停止する。合法と確認できる非追跡需要がない場合は広告なしで配布する。
- **残件の分担**。開発者で確認できるのは画面上の値と対象範囲、最終ビルドの統合Privacy Report、実機で既存の選択を再利用した限定的な信号・通信先確認。前回試験は設定やSDKが変わった箇所だけ差分検証する。Googleに確認するのは採用版の識別子宣言、サーバー側の目的・関連付け、Google需要と第三者需要ごとの制限、追跡しない経路をアプリ単位に固定できるか。回答が得られない、または同条件で追跡を排除できない場合は、本番有効化しない。

### App Store Connect 申告案と本番ポリシーの改定要件

広告付きビルドの提出入力は保留。以下は採用版の同梱宣言に基づく提出前の照合表であり、最終値は提出対象アーカイブ・実機・提供元文書で確定する。Appleの「収集」はリアルタイム要求処理に必要な時間を超えてアクセス可能にする端末外送信を指す。一時的なIPの受信と、保持されたIPやIP由来の概略位置は分けて判定する。媒体の自社広告を実際に行うかを確認し、マニフェストの開発者広告用途を無条件に転記しない。 [Appleの入力区分・収集の定義](https://developer.apple.com/app-store/app-privacy-details/)

| App Store Connectの項目 | 収集・利用目的の候補 | 関連付け・追跡の扱い |
|---|---|---|
| おおよその位置情報、製品の操作 | Mobile Adsの第三者広告・分析、UMPのアプリ機能。IP保管とIP由来位置を資料で照合。 | Mobile Adsの同梱宣言は関連あり・追跡なし、UMPは双方なし。統合時は実際に関連付ける経路が一つでもあれば関連あり。 |
| 広告データ | 広告の表示・操作の測定、第三者広告・分析を候補にする。 | Mobile Ads同梱宣言は関連あり・追跡なし。本番での測定方法を照合。 |
| 端末ID | 実際に収集する対象識別子と第三者広告・分析目的の有無を要照会。 | Mobile Ads同梱宣言は関連あり・追跡あり。この差を解消する根拠が得られるまで「追跡なし」での提出保留。 |
| パフォーマンス・その他の診断・クラッシュ | Mobile Adsの診断・分析と広告用途、UMPのパフォーマンスはアプリ機能。クラッシュはMobile Adsの宣言上は分析。 | 同梱宣言は関連なし・追跡なし。保持、用途とユーザーに紐付く可能性を確認。 |
| 抽選データ、カメラ・QR、問い合わせ | 抽選データ・カメラ・QRの処理はアプリ内で、広告SDKへの受け渡しなし。利用者が任意にQRを共有する操作は区別する。問い合わせメールはWebのポリシーで開示済み。将来アプリ内から収集する場合はメールアドレス・問い合わせ内容等を別に判定する。 | 端末内のみのデータは収集対象外。メールアドレス等がアプリから送信される新機能を追加した場合は、任意開示の例外も含めて再評価。 |

本番向けの日英ポリシーは、適用版・改定日とVer.1.1の広告なしを引き続き区別する。データの項目・送信先（Googleおよび対象需要・提供先）・提供目的・保持や削除の基準、ローカル保存、利用者が選べる設定・拒否・撤回、地域／年齢保護と広告を停止する条件、問い合わせ先を実態に合わせる。現行の端末内処理・QR共有・問い合わせ保存の説明は維持。アプリ内・UMP・App Store Connectのリンク先と、第三者が提供する保護を確認する。 [Apple審査基準5.1](https://developer.apple.com/app-store/review/guidelines/#data-collection-and-storage) [Google Publisher Policies](https://support.google.com/admob/answer/10502938)

### 日本限定案と開発標準への引継ぎ

| 配信範囲 | 省略できる条件・必要な対応 |
|---|---|
| 日本のApp Storeだけ | ストアの国・地域はApple Accountベース。海外旅行・移動、既存海外ユーザー等の実際の広告要求元まで日本に制限する証拠にはならない。これだけで欧州・米国の同意工程の省略を決めない。 [Appleの配信国設定](https://developer.apple.com/help/app-store-connect/manage-your-apps-availability/manage-availability-for-your-app-on-the-app-store) |
| 広告・対象となる同意処理も日本の利用に限定できる構成 | 日本外・地域不明で対象処理が始まらないことを確認できる場合、その本番構成について欧州TCFメッセージ・パートナー・撤回、米国州別メッセージとGPP/RDPの配信試験をリリース必須工程から外せる。既存結果は将来の地域拡大用に保持。追跡の判定、年齢・不明地域の停止、第三者への送信・目的・保存等の開示、Appleの申告、Googleの要件、日本の個人情報保護法上の第三者提供・個人関連情報と電気通信事業法の外部送信規律の適用確認は必要。日本限定を理由に委託・第三者提供や法の適用を推定しない。 [個人情報保護委員会Q&A](https://www.ppc.go.jp/personalinfo/faq/APPI_QA/) [外部送信規律の手引き](https://public-comment.e-gov.go.jp/pcm/download?seqNo=0000323619#page=39) |

共通開発標準には、アプリの配信地域と実際のSDK処理地域を別管理し、対象年齢・不明時の停止、SDK版・データ項目・契約範囲・提供先・共通設定の影響、同意UI・信号・広告要求・配信制限を別々に記録する手順を引き継ぐ。画面証拠には生の識別子や同意文字列を残さない。他アプリへは確認手順を展開し、アプリID・ポリシー・設定値を無条件に共通化しない。

### Googleへの問い合わせ文案（送信していない）

**Subject: AdMob iOS 13.0.0 / UMP 3.1.0 — verifying non-tracking delivery without ATT**

> We are evaluating production use of AdMob in Prekuji, a general-audience iOS app. We use Google Mobile Ads SDK 13.0.0 and UMP 3.1.0, do not request ATT authorization or collect a user’s age, and have no mediation adapters or consent syncing. Before SDK start we disable publisher first-party ID and publisher privacy personalization, apply TFUA in both SDKs, and set a G ad-content rating. The banner request includes `npa=1`. Production ads are currently disabled.
>
> 1. For this specific configuration, is there a supported way to limit AdMob demand per app or ad unit so that Google and eligible buyers do not link app-derived user or device data with data from other companies for ad targeting or measurement, or share it with a data broker for tracking? Please identify supported settings and contractual or technical documentation, and distinguish Google demand from third-party bidding. Please include Japan-only use and any region restrictions.
> 2. The 13.0.0 privacy manifest declares Device ID used for tracking. Which device identifiers, IP-derived location, interactions, and diagnostics may be transmitted or retained in this configuration, including during SDK initialization and UMP updates? Which settings prevent the declared tracking use? Please distinguish NPA/PPT, RDP, LTD and programmatic LTD, including whether LTD with programmatic demand off can serve through our banner without mediation.
> 3. Is all-user TFUA supported for an age-unknown general audience with this SDK version, and which distinct protections remain necessary for child-directed or regional traffic? On EU decline/withdrawal and US opt-out, a test banner may be requested again after restart while the choice remains saved. Which mode and recipient restrictions can we verify, and how can we verify them without serving production ads? Can messaging and ad-partner restrictions be applied to this app only, without changing our other app’s settings?
>
> We are looking for documented behavior for this configuration, including differences from current SDK versions. We can provide the app ID and screenshots without user identifiers if needed.

STEP03.8.1の変更は本管理文書のみ。本番広告、ATT、AdMob、DangoStack、公開ポリシー、App Store Connectは変更していない。

## STEP03.8.2 本番広告の受入基準（STEP03.8.1の判断基準を更新）

**公開準備は進行可。本番広告は提出候補の最終確認と開発者承認まで無効。** Apple・Googleの公式仕様、採用版マニフェスト、コードおよび実際の配信設定、既存の試験結果を組み合わせて合理的に判断する。Googleへの個別照会とサーバー内部の全処理の実測は必須条件から外す。STEP03.7.6の試験結果を再利用し、SDK・設定・対象地域が変わる箇所だけ追加確認する。

| 受入条件 | 確認済みと残件 |
|---|---|
| 非パーソナライズ・ATTなし | NPA/PPT、Publisher first-party ID無効化、ATTなしを既存コード・試験で確認済み。承認対象のアプリ・広告ユニットと対象地域について、実効設定がこの方針に合い、拒否・撤回後の広告要求が許容する処理だけになるか確認。標準フォームの文言やパートナー数だけでは不合格としない。 |
| 年齢保護 | 年齢入力なし、年齢不明者を成人扱いせず、現行の全員TFUAをUMPと広告SDKの両方に渡し、広告上限Gを維持する。技術動作は確認済み。対象層・地域に対する適切性は公開範囲とあわせて確認する。TFUAで成人向けフォームも抑制されるため、地域要件との両立に根拠がない場合は該当地域の配信を停止する。 |
| 最終アーカイブ・追跡の照合 | ローカルの既存署名なしReleaseには両SDKのマニフェストが同梱され、Mobile Ads 13.0.0はDevice IDに追跡用途あり、両SDKとも追跡ドメインの列挙なし。最終広告版アーカイブは確認できていない。Xcode Organizerの Generate Privacy Report を使い、提出候補のデータ種類、目的、関連付け、追跡を実効設定・公式仕様と照合する。SDKの宣言だけで現行構成に追跡があるとは判定せず、ドメインの列挙がないことも追跡なしの証明に使わない。端末IDの宣言との差など具体的な疑問が残る場合に限り、InstrumentsのPoints of Interestで初回起動と広告要求周辺の追跡関連通信を補助確認する。通信の観測だけでサーバー側の利用を断定しない。 [Xcodeのプライバシーレポート](https://developer.apple.com/documentation/bundleresources/describing-data-use-in-privacy-manifests) [Appleの通信確認手順](https://developer.apple.com/documentation/xcode/detecting-when-your-app-contacts-domains-that-may-be-profiling-users/) |
| App Store Connectと公開ポリシー | 現行ページはVer.1.1とテスト広告向け。提出候補のデータ種類・目的・関連付け・追跡、地域別の選択・撤回経路を本番用の申告と日英ポリシーに反映し、同じ構成についての説明になっていることを確認する。 [Appleのプライバシー申告](https://developer.apple.com/app-store/app-privacy-details/) |

全条件を満たし、開発者が承認した構成だけを有効化する。具体的な矛盾が残る場合は該当経路・設定を停止または変更して、該当箇所のみ再確認する。広告の有効化、製品コード・外部サービス・公開ポリシーの変更は今回行っていない。

## STEP03.8.3 本番構成とVer.1.2提出候補の準備

**広告無効のRelease候補を作成。本番広告の有効化と提出は保留。** STEP03.8.2の受入基準を適用した。製品側の変更は `GiftExchange.xcodeproj/project.pbxproj` のみ。Debug・ReleaseをVer.1.2（ビルド4）に設定した。ビルド4は前回の公開ビルド3から採番したローカル候補で、App Store Connectでの使用状況は未確認。Releaseに承認済みのプレくじ固有App IDとホーム用バナーIDを設定し、 `ADMOB_PRODUCTION_PRIVACY_APPROVED=NO` を維持した。Debugは固有App IDと固定の公式テストバナーを使用する。

### 配信条件・検証結果

- **配信停止構成 PASS。** 承認フラグがNOなら `AdMobConfiguration.current` はnilになり、ホームで広告・UMPのコントローラーを生成しない。アーカイブの広告設定値を複製したローカルBundleで、この判定をRelease・Debug両方で実行した。Releaseは実IDを含んでも広告経路なし、Debugは公式テストユニットを返すことを確認。テストは設定判定だけで、SDKや本番広告の通信を開始していない。
- **プライバシー設定の維持 PASS（コード・既存試験）。** NPA/PPT、ATT要求なし、Publisher first-party ID無効、上限G、全利用者TFUAを維持。UMPと広告SDKへ個別にTFUAを渡す。新たな地域判定や位置情報取得は追加しない。STEP03.7.6の地域・年齢・更新失敗・拒否・撤回の試験は再利用した。 [Googleの年齢と広告設定](https://developers.google.com/admob/ios/targeting)
- **配信対象の年齢・地域の最終承認は未確認。** 全員TFUAはEEA・英国・スイスで成人向け同意要求まで抑止し得るため、そのまま同意取得済みとして運用しない。米国はGPP/RDPの実効制限、選択反映と広告要求を別に確認する。現在のアプリに承認済み地域を個別に判定する構成はなく、全地域で開始前に広告・UMPを停止している。承認不能の地域だけを除外する案を採る場合、位置情報を新規取得せずに広告リクエストを出す前に対象を制限できる方法を確認する。信頼できる条件が設定できない間は全体停止を維持。App Storeの配信国や `canRequestAds` だけを地域・同意の証拠に使わない。 [欧州のTFUAと同意](https://developers.google.com/admob/ios/privacy/gdpr) [米国のGPP/RDP](https://developers.google.com/admob/ios/privacy/us-states)
- **Releaseアーカイブ・診断隔離 PASS。** 既存の自動署名でApple Developmentのアーカイブを作成。アーカイブは `~/Library/Developer/Xcode/Archives/2026-12-29/GiftExchange-1.2-4-STEP03.8.3-AdsOff.xcarchive`。製品Bundle IDと最低対応OS17.0、Ver.1.2（4）、本番承認フラグNOを確認。ATT・位置情報の許可説明キーなし。Debugの地域・年齢・リセット・強制失敗引数、テスト端末設定と公式テストユニットのReleaseバイナリへの混入なし。利用可能なローカル署名IDはApple Developmentのみ。App Store配布署名・書き出しは未確認。署名資産・設定は変更していない。
- **統合プライバシーレポート PASS（生成・内容確認）。** Xcode OrganizerでVer.1.2（4）を選び、Generate Privacy Reportで `GiftExchange-1.2-4-STEP0383-PrivacyReport.pdf` を既存の非公開保管先に出力。PDFとアーカイブの両SDKのマニフェストを照合した。Google Mobile Ads 13.0.0のDevice IDはTracking YES／Linked YES、UMP 3.1.0の統合レポートでは追跡用途なし。マニフェストは既存Releaseとバイト一致し、追跡ドメインの列挙はない。統合レポートはSDKの宣言であり、本番経路の追跡実測や追跡なしの証明ではない。広告を停止したこの候補で通信を観測しても有効化後のDevice IDの用途は確認できないため、今回はInstrumentsによる通信確認を実施しなかった。最終構成で具体的な矛盾が残る場合は、公式テスト広告の実機で起動・UMP更新・バナー要求の該当区間だけを観測する。 [Appleのプライバシーレポート](https://developer.apple.com/documentation/bundleresources/describing-data-use-in-privacy-manifests) [追跡関連ドメインの確認](https://developer.apple.com/documentation/xcode/detecting-when-your-app-contacts-domains-that-may-be-profiling-users/)

### App Store Connectの入力案

下表は**広告有効版**の候補。第三者広告SDKの収集を前提とした「データを収集する」を推奨し、個々の項目は提出ビルドで実際に収集するデータに合わせる。広告無効版を提出する場合は本表を転用せず、SDKが開始されない実構成に照らして判断する。統合宣言の「開発者の広告またはマーケティング」はSDKの用途として出力されている。本アプリでの該当用途が確認できたときに選択し、省略する場合も実構成を根拠にする。 [Appleの収集・リンク・追跡の定義](https://developer.apple.com/app-store/app-privacy-details/)

| データ種類 | 収集・利用目的の推奨入力 | 利用者との関連付け | 追跡 |
|---|---|---|---|
| おおよその位置情報 | 収集候補。第三者広告・アナリティクス＋UMPのアプリ機能。IP由来の推定位置と、リアルタイム処理に限るIPを区別する。位置権限は追加していない。 | あり候補。Mobile Adsはあり、UMPはなし。 | なし候補。実構成照合後に確定。 |
| デバイスID | 収集候補。該当する識別子を確認し、第三者広告・アナリティクス。 | あり候補。 | **保留。統合宣言はあり。** 収集・用途が残るなら実態に沿って「あり」であり、ATTなしの本番構成は承認しない。公式仕様と実効設定で追跡用途を除外できる場合に限り「なし」を選択する。収集自体を除外できる根拠があれば項目の要否を再判定。 |
| 製品の操作 | 収集候補。第三者広告・アナリティクス＋UMPのアプリ機能。 | あり候補。Mobile Adsはあり、UMPはなし。 | なし候補。 |
| 広告データ | 収集候補。第三者広告・アナリティクス。 | あり候補。 | なし候補。 |
| クラッシュデータ | 収集候補。アナリティクス。 | なし候補。 | なし候補。 |
| パフォーマンスデータ | 収集候補。第三者広告・アナリティクス＋UMPのアプリ機能。 | なし候補。 | なし候補。 |
| その他の診断データ | 収集候補。第三者広告・アナリティクス。 | なし候補。 | なし候補。 |
| 抽選入力・結果・QR・問い合わせ | アプリ内に留まる抽選情報と任意のQR共有操作は、アプリの収集項目に追加しない。問い合わせメールは日英ポリシーに明記。アプリ内の送信機能を追加する場合は連絡先・ユーザーコンテンツ等を別評価。 | 対象外。 | 対象外。 |

日英の本番向け改定案は `~/Library/Application Support/KSasaki Apps/Prekuji/Private/prekuji-v1.2-production-privacy-STEP0383.md` に保存。Ver.1.1の広告なし、端末内処理、問い合わせ運用を維持し、Ver.1.2の広告配信・選択の説明を追加した。配信地域、提供先、保存・削除、Device IDの利用と追跡の該当性は確定欄として残した。草案・PDFはリポジトリ外で公開していない。

### 開発者による確認・承認の順序

1. **AdMob**。Apps → プレくじ → App settings／Ad unitsでApp IDとホーム用バナー、App readiness・Policy centerを照合。Blocking controlsでプレくじの上限G、Mediationで当該バナーが未割当、IDFAメッセージ・同意同期を使わないことを確認する。Privacy & messagingの欧州／米国 → Manageでメッセージがプレくじに割り当たっていること、対象国・州、拒否・撤回の入口、Learn moreのポリシーURLを確認する。Settingsのパートナー・プログラマティックLTD等はSTEP03.8.1の確認表を参照し、DangoStackが影響する共通設定は操作しない。公開範囲、全年齢保護と同意要件、同意なし・拒否後・更新失敗時に停止する範囲を承認する。
2. **最終実機スモーク**。別Bundle IDのDebug・公式テスト広告で、変更がある地域・設定のみ、フォームのリンクと拒否／撤回後の再起動、実回線切断・復旧後の挙動を確認する。必要な通信確認はこの環境で行い、生のID・同意文字列は保存しない。広告停止のRelease候補は、署名環境を整えた後、隔離端末でホームに広告や自動フォームが出ない状態と既存履歴の利用を確認する。
3. **App Store Connect**。マイApp → プレくじ → iOS Ver.1.2で未使用ビルド番号、配信地域と年齢区分を確認し、最終アーカイブに合うビルドを選ぶ。アプリのプライバシー → データの種類で、上表の確定値をもとに種類・目的・関連付け・追跡を入力し、プライバシーポリシーURLがGitHub Pagesであることを確認する。広告有効版なら、承認済みの日英ポリシーを申告と揃える。既存公開サイト・申告の更新は別途承認後に実施。 [App Store Connectのアプリのプライバシー](https://developer.apple.com/help/app-store-connect/manage-app-information/manage-app-privacy)
4. **最終アーカイブ**。必要な承認後のみ広告有効化を検討。切替またはSDK・設定変更後はReleaseを再アーカイブし、プライバシーレポートとマニフェスト、広告フラグ・ID、Debug設定除外、バージョン・ビルド番号、Bundle ID、最低OS、配布署名を再照合する。Device IDの矛盾、地域・年齢保護、申告との不一致が残れば広告は無効のままとする。承認対象には「広告なしで出す」か「確認条件を満たした広告付き版に進む」かを明示する。

本工程で公開ポリシー、AdMob管理画面、App Store Connect、DangoStackは変更していない。push、マージ、アップロード、審査提出は未実施。

## STEP03.8.4 A案の採用と公開前の判断

開発者が **A案（ATTを要求しない広告運用）** を採用した。配信方針の決定として記録する。広告有効化は今回実施せず、Releaseの `ADMOB_PRODUCTION_PRIVACY_APPROVED=NO` を維持する。

### 公開可能と判断できる事項

- **設定・検証は受入済み。** 採用中のMobile Ads 13.0.0では、バナーに `npa=1` を指定し、初期化前に `publisherPrivacyPersonalizationState = .disabled` と `setPublisherFirstPartyIDEnabled(false)`、広告上限Gを設定している。ATT要求を追加していない。UMP 3.1.0の `isTaggedForUnderAgeOfConsent` と、採用中のMobile Ads版の `tagForUnderAgeOfConsent` は別々に設定される。現行公式資料の `ageRestrictedTreatment` は13.3.0以降で、採用版へそのまま適用しない。SDK同梱のマニフェストは維持する。 [Publisher first-party IDの無効化](https://developers.google.com/admob/ios/privacy/strategies) [PPTとNPA](https://support.google.com/admob/answer/14323214) [採用APIと新APIの版差](https://developers.google.com/admob/ios/rel-notes)
- **広告なしの公開準備は進行可。** STEP03.8.3のVer.1.2（4）候補は、実IDが設定されていても承認フラグNOでアプリの広告・UMP経路を開始しない。広告なしで先行公開する場合は、そのビルドの実態に合わせて申告と日英ポリシー上の適用版を確定し、配布署名・ビルド番号を確認する。広告付き本文や下表の広告付き申告値を転用しない。STEP03.7.6の同意・拒否・撤回とSTEP03.8.3のアーカイブ・統合レポートを再利用し、再ビルド、通信再実測、Googleへの個別照会は実施していない。

### 開発者判断が必要な事項

1. **年齢保護と地域。** 一般利用者向け、年齢入力なし、広告上限Gを基本とする。年齢不明者を成人とみなさない現行の全利用者TFUAを維持する案を推奨。ただしTFUAは欧州の成人向け同意フォームも抑止し得る。4+の年齢区分や広告上限Gでは、この地域要件を代替できない。欧州（EEA・英国・スイス）の同意と米国対象州の拒否・撤回に適合する制限が確認できない地域は広告を停止する。現行のReleaseには実際の広告要求元を地域別に止める仕組みがないため、対象範囲を安全に限定できない間は全体停止。地域判定のための新たな位置情報収集は提案しない。全利用者TFUAを一律解除する場合は、同意年齢未満・年齢不明時の保護を別途設計してから再承認する。 [Googleの欧州同意・TFUA](https://developers.google.com/admob/ios/privacy/gdpr) [米国のGPP/RDP](https://developers.google.com/admob/ios/privacy/us-states)
2. **Device IDと拒否後の配信。** 統合レポートのDevice IDはTracking YES／Linked YES。NPA/PPT、ATT要求なし、first-party ID無効化はそれぞれ有効な制限だが、「追跡なし」の申告を単独で裏付けない。公式仕様と対象アプリの実効設定、広告需要の範囲を照合し、矛盾が残る経路は配信対象から外す。STEP03.7.6では拒否・撤回の選択が保持されても、再起動後に公式テスト広告を要求した。 `canRequestAds` を同意の根拠に使わず、許容される制限付き処理を確認できない場合は、再起動後も要求を停止する。追加の実機・通信確認は、この二点を判断できる箇所に限定する。Google内部の全件実測や個別回答を公開条件としない。 [Appleの追跡定義](https://developer.apple.com/app-store/app-privacy-details/) [Googleの配信モード](https://developers.google.com/admob/ios/privacy/ad-serving-modes)

#### App Store Connectの最終入力案（広告付き版）

「データを収集する」を選び、以下を初期入力案とする。目的・関連付け・追跡の最終値は、承認された配信経路で実際に収集・保持するデータに合わせる。統合レポートの全行はSTEP03.8.3のとおり。「開発者の広告またはマーケティング」はMobile Adsの一般宣言に含まれるため、最終構成で該当する場合は追記し、省略する場合はその根拠を記録する。端末内処理のみの抽選・履歴、任意に共有するQRは収集欄に追加しない。問い合わせメールはポリシーで別途説明する。 [Appleの収集・関連付け・追跡の入力基準](https://developer.apple.com/app-store/app-privacy-details/)

| データ種類 | 利用目的の推奨入力 | 関連付け | 追跡 |
|---|---|---|---|
| おおよその位置情報 | 第三者広告、アナリティクス、アプリの機能（UMP）。IP由来の位置の保持と一時的なIP受信を区別。 | あり（Mobile Ads） | なし候補 |
| デバイスID | 収集する場合は第三者広告、アナリティクス。 | あり候補 | **未確定。統合宣言はあり。** 未収集または追跡用途の除外を、公式仕様と最終設定で説明できる場合にのみ「なし」または項目なし。実際に追跡が残る場合は広告有効版をA案として提出しない。 |
| 製品の操作 | 第三者広告、アナリティクス、アプリの機能（UMP）。 | あり（Mobile Ads） | なし候補 |
| 広告データ | 第三者広告、アナリティクス。 | あり | なし候補 |
| クラッシュデータ | アナリティクス。 | なし候補 | なし候補 |
| パフォーマンスデータ | 第三者広告、アナリティクス、アプリの機能（UMP）。 | なし候補 | なし候補 |
| その他の診断データ | 第三者広告、アナリティクス。 | なし候補 | なし候補 |

**日英改定案**は非公開保管先の `~/Library/Application Support/KSasaki Apps/Prekuji/Private/prekuji-v1.2-production-privacy-STEP0384-A.md`。Ver.1.1の広告なし、抽選データ・QR、問い合わせの説明を維持し、Ver.1.2の非パーソナライズ広告、年齢入力・ATTなし、処理の目的、設定・撤回の説明を記載した。公開前に、実際に関与する提供先、適用地域と拒否後の停止・制限、必要な保存・削除の開示、改定日を確定し、上表と照合する。

#### 管理画面での操作（開発者が承認後に実施）

1. **AdMob → Apps → プレくじ**。App settings / Ad unitsで固有App ID・ホーム用バナーの対応、Blocking controlsで上限G、Policy centerで準備状態を確認。Mediationで当該バナーに想定外の割当がないことを確認する。
2. **AdMob → Privacy & messaging**。European regulations / US state regulations → Manageでプレくじ専用メッセージの割当、対象地域、拒否・撤回の選択肢、欧州フォームのLearn moreのポリシーURLを確認。IDFAメッセージとアプリ間同意同期は使わない。アカウント共通のパートナー・RDP・LTDは確認にとどめ、変更が必要ならDangoStackへの適用範囲を確認して別途判断。標準フォーム文言やパートナー数単独を不合格条件にしない。 [AdMobの設定範囲](https://support.google.com/admob/answer/10107561) [ポリシーURLの設定](https://support.google.com/admob/answer/10113106)
3. **App Store Connect → プレくじ → アプリのプライバシー**。確定した項目・目的・関連付け・追跡とGitHub Pages URLを照合する。Ver.1.2画面でビルド4の利用可否、配信地域、年齢区分、署名済み提出候補を確認。広告付き版を進める判断が出た場合は、そのビルドの統合レポートと本番ポリシーを同じ構成で確認する。 [App Store Connectの入力手順](https://developer.apple.com/help/app-store-connect/manage-app-information/manage-app-privacy)

### 公開後でも対応可能な事項と開発標準への引継ぎ

承認済みの範囲で公開できた後、配信率、Policy centerの警告、フォーム到達性を確認する。SDK更新、追加配信地域、広告種別の拡大、DangoStackへの水平展開は別工程とし、今回の本番化を成立させるための前提にしない。運用中に追跡・年齢保護・地域設定の不整合が判明した場合は、影響する配信を止めて再確認する。

他アプリでも、公式テストユニットと本番承認フラグの分離、SDKの版とマニフェスト、広告要求前の制限設定、地域・年齢不明の停止条件、拒否後の再起動、提出アーカイブの統合レポートと申告・ポリシーの突合を再利用する。再テストは設定を変更した経路に絞り、アプリごとのIDと共通アカウント設定の影響範囲を記録する。

本工程は管理文書と非公開文案を更新した。製品コード・SDKマニフェスト・外部設定は維持した。本番広告の有効化、ポリシー公開、審査提出、push、mainへのマージは行っていない。

## STEP03.9.2 管理画面照合後の配信構成と公開判断

**一般利用者向けの標準構成を設計方針として採用する。現行ビルドでの本番広告有効化は保留。** STEP03.7.6の選択・再起動・公式テスト広告の証拠と、STEP03.8.3のVer.1.2（4）の統合プライバシーレポートを再利用した。追加確認は、広告報告の審査要件と公開を阻害する設定差に限定した。

### STEP03.9.1の開発者による管理画面確認

| 確認項目 | 結果 |
|---|---|
| アプリ識別子・広告枠 | AdMob App ID、バナー広告ユニットID、App Store IDが実装と一致。 |
| 広告内容と需要 | プレくじ個別の広告上限G。追加メディエーショングループなし。 |
| 確認・審査 | `app-ads.txt` の内容は正しい。所有権確認・広告配信準備審査は保留。ポリシーセンターに問題・不承認アプリの表示なし。 |
| 地域別メッセージ | 欧州・米国のプレくじ専用メッセージは公開済み。IDFA説明メッセージは未作成。 |
| パートナーとオプション | 欧州198社、米国0社。欧州の広告ソース自動追加、同意モード、特殊機能2、同意同期等は無効。 |
| 変更範囲 | アカウント共通設定は変更しない。今回、開発者報告を記録し、管理画面を再操作していない。 |

欧州198社は管理画面の現在値、STEP03.7.6の211社は当時のフォーム表示。米国0社も当該パートナー設定の表示値。件数を実際の通信先、配信モード、データ提供の有無の証拠に使わない。ポリシーセンターに指摘がないこととApp readinessの承認は区別する。所有権確認の状況と配信準備承認は通常の本番配信前に確認する。 [Googleの欧州パートナー設定](https://support.google.com/admob/answer/10113004) [GoogleのApp readiness](https://support.google.com/admob/answer/10564477)

### 推奨する標準構成と公開前に確認する差分

- **対象年齢とTFUA。** 一般向け、年齢入力なし、NPA/PPT、ATT要求なし、Publisher first-party ID無効、広告上限G、追加メディエーションなしを維持する。全利用者TFUAを広告付き版の恒久設計にはしない。年齢保護が必要と分かる場合、利用できる既存の年齢情報に応じて対象処理を適用するか広告を停止する。真に一般向けで年齢を取得していない通常経路では、地域・年齢保護に適合する範囲に限り、広告SDKのTFUAは未指定、UMPは年齢未満タグを立てずに地域別選択へ進む案を採る。UMPでタグを立てないことは年齢確認を意味しない。年齢不明者にも許容できる運用を説明できない地域・条件は、広告処理を始める前に止める。採用版はMobile Ads 13.0.0の `tagForUnderAgeOfConsent`（未指定可）とUMP 3.1.0の `isTaggedForUnderAgeOfConsent`（Bool）を個別に扱う。TFUAと児童向け取扱いのTFCDは別。全員TFUAは欧州の同意を要する成人にもフォームを出さない場合があるため、一律解除・一律適用のどちらも公開可の根拠にしない。現行コードは変更せず、全体停止を維持した。 [Googleの欧州同意・TFUA](https://developers.google.com/admob/ios/privacy/gdpr) [Googleの年齢・広告設定](https://developers.google.com/admob/ios/targeting) [FTCの一般向け・児童向けの区別](https://www.ftc.gov/business-guidance/resources/complying-coppa-frequently-asked-questions)
- **UMPの拒否・撤回。** STEP03.7.6で欧州の選択保持、撤回直後の停止、再起動時のテスト広告再要求を確認済み。現行は広告プライバシー設定を開いた起動中のみ停止し、次回起動ではUMPを再評価する。 `canRequestAds` を肯定的な同意として扱わない。欧州では、必要な目的の同意・処理条件を満たす経路のみ広告要求し、拒否・撤回時に許容される制限付き処理を裏付けられなければ再起動後も要求を止める。更新失敗時も停止する。
- **米国のRDP/GPP。** オプトアウトの再起動後の保持とGPP信号の存在は確認済み。Googleの公式仕様ではSDKが保存済みGPP信号を尊重する。現行はUMP/GPP経路で、アプリ独自の `gad_rdp` 強制指定はない。GPPの存在、パートナー表示0社、テスト広告の再要求のみで本番のRDP適用や提供先を確定しない。対象州で想定する制限が有効と確認した経路だけ配信する。不足時はプレくじのアプリ側でRDPを明示する案を評価し、それでも要件を満たせない条件では停止する。共通設定は変更しない。 [Googleの米国向けGPP/RDP](https://developers.google.com/admob/ios/privacy/us-states) [RDPの範囲](https://support.google.com/admob/answer/14125907)
- **不適切な広告の報告。** Apple 2.5.18は広告があるアプリに利用者向けの報告手段を求める。Googleには広告内のAdChoices → 広告について → 報告する導線があるが、プレくじの既存証拠はテストバナーまでで、広告内の報告操作は未確認。アプリ独自の広告報告導線も現行コードにはない。広告付き版ではまず広告内で報告できること、広告のターゲティングに使われた情報をアプリ内で確認できることを確認する。報告が一部の広告で利用できなければ、ホームの広告付近に「不適切な広告を報告」を追加し、既存窓口への報告経路を設ける。報告には掲載日時・広告の概要など必要最小限の情報を使い、参加者名やQR内容は含めない。運営者はAd Review Centerから特定できた広告をブロック・報告できる。運営者用画面は利用者向けの導線とは別。 [Apple審査基準2.5.18](https://developer.apple.com/app-store/review/guidelines/#software-requirements) [Googleの利用者向け広告報告](https://support.google.com/My-Ad-Center-Help/answer/13861201) [AdMob運営者向け広告報告](https://support.google.com/admob/answer/7672109)

### Device ID・App Store Connectの最終判定

**現行の広告付きA案では「追跡なし」を確定できないため、有効化不可。** Mobile Ads 13.0.0の統合レポートではDevice IDが `Tracking YES / Linked YES`。GoogleはATT許可がなければIDFAを送信しないと説明するが、公開開示には別の端末識別子も含まれ得る。NPA/PPT、first-party ID無効、管理画面の今回の確認値では、採用版・実際の配信経路で宣言された追跡用途を除外したことまで確認できない。同梱宣言を今回の実行で追跡が起きた証拠とは扱わず、マニフェストを修正しない。個別問い合わせや全通信の調査を必須条件にしない。 [GoogleのATTとIDFA](https://developers.google.com/admob/ios/privacy/idfa) [SDKデータ開示](https://developers.google.com/admob/ios/privacy/data-disclosure) [Appleの追跡・関連付けの定義](https://developer.apple.com/app-store/app-privacy-details/)

- **広告付き版の申告。** STEP03.8.4のデータ種類別入力案を維持。Device IDは宣言上「関連付けあり・追跡あり」を出発点とし、最終構成の実効設定で追跡用途が除外される資料が揃った場合に限って「追跡なし」、収集自体がない根拠があれば項目対象外を検討。追跡が残る場合にラベルで「あり」を選んでも、ATTなしで配信できることにはならない。
- **先行公開の代替案。** Ver.1.2を広告無効で先行公開する。広告なしの申告は提出候補の実際のSDK挙動・処理を基に確定し、広告付きの入力案を転用しない。SDK同梱による挙動や提出時の説明が解消できなければ、広告SDKを含めない配布構成も候補とする。配信地域だけを狭める案は、広告要求がその範囲に限定できる場合に使い、Device IDと広告報告の条件は引き続き適用する。
- **有効化を検討できる次の条件。** 対象地域・年齢別の配信判定と拒否後の停止を実装・確認し、広告報告導線を確保。Device IDと最終アーカイブの申告を揃え、公開ポリシーとApp readinessを確認してから、開発者承認に基づいて有効化する。差分検証は、地域別の停止判定、拒否・撤回後の再起動、報告導線の新規確認に限る。

今回の変更は管理文書のみ。製品コード、SDK、外部設定、本番広告は変更せず、push・審査提出は行っていない。

## STEP03.9.3 広告付きVer.1.2の審査に向けた差分

開発者判断として、広告付きVer.1.2を一度のApp Store審査で公開する案を優先する。Releaseの本番承認フラグはNO。ATT要求なし・一般向け・年齢入力なし・広告上限G・ホームのみ・NPA/PPT・Publisher first-party ID無効を維持した。既存のSTEP03.7.6とSTEP03.8.3の検証を再利用し、製品コードの変更は `GiftExchange/Advertising/HomeAdBanner.swift` に限定した。

### 実装と差分検証

| 項目 | 差分と確認結果 |
|---|---|
| 年齢保護 | 全利用者TFUAをやめ、年齢を尋ねない一般向け経路ではMobile AdsのTFUAを未指定とし、UMPの年齢未満タグを立てない。成人と認定する処理や位置情報取得は追加していない。既知の年齢未満を模擬するDebug条件では、UMPと広告SDKを開始する前に停止。iOS 17.5で停止ログのみを確認した。現行Releaseは年齢情報を取得しないため、この試験は実利用者の年齢判定を証明しない。 [GoogleのUMPとTFUA](https://developers.google.com/admob/ios/privacy/gdpr) |
| 欧州の拒否・撤回 | UMP更新・フォーム処理が成功し、SDKが要求可能で、適用されるTCFのPurpose 1とGoogleのベンダー同意（ID 755）がある場合のみ、当該NPA経路に進む。その他のTCF目的・ベンダー条件はSDKが評価する。拒否・撤回・信号欠如では制限付き広告への自動フォールバックを行わない。iOS 26.4で同意後の公式テスト広告を受信し、撤回直後に非表示、リセットなしの再起動後は `canRequestAds=true` でもバナー要求を停止した。フォームでは211社と表示され、STEP03.9.1の管理画面報告198社と一致しなかった。フォームと管理画面の割当・公開版・パートナー反映を再照合する。件数差は実際の送信先や追跡の証拠にしない。 [TCFの必要条件](https://support.google.com/admob/answer/9760862) [GoogleベンダーID](https://support.google.com/admob/answer/9999955) |
| 米国のGPP/RDP | UMPで設定入口が必要な経路では、GPP信号がなければ広告を停止する。GPPを保持する経路では `gad_rdp=true` をSDK開始・広告要求前に設定し、オプトアウト前から制限する。設定フォームを開いた起動中は従来どおり停止。iOS 26.4でオプトアウト前と、選択保存後のリセットなし再起動の両方で、RDPを明示した公式テスト要求と受信を確認。制限が本番のすべての需要・提供先で実効的であることまでは確認していない。対象地域外はiOS 17.5で公式テストバナーを受信。 [Googleの米国GPP/RDP](https://developers.google.com/admob/ios/privacy/us-states) |
| 広告報告 | ホームの表示中バナーに「広告について・報告」を追加。アプリ内で非パーソナライズ指定と利用され得る情報を説明し、「不適切な広告を報告」で既存サポート窓口へのメール作成を開く。メールを開けない場合はアプリ内Safariでサポートページを開く。ダミーのシミュレーターでアラート、報告アクション、サポートページ・メール宛先、ホームへの復帰を確認。メールを送信していない。実機のメール作成経路と、実際に配信される広告で個別のターゲティング情報をアプリ内で確認できるかは最終確認に残す。 [Apple審査基準2.5.18](https://developer.apple.com/app-store/review/guidelines/#software-requirements) |
| ビルドと隔離 | Debugシミュレーター用・署名なしRelease実機用のビルドは成功。Releaseの広告承認NO、iOS 17.0、ATT・位置情報の許可説明キーなし、Debug引数・公式テストユニットの混入なし。両SDKのマニフェストはSTEP03.8.3のアーカイブとバイト一致。新しい提出用アーカイブは未作成。 |

### Device IDの申告判断と公開条件

**現在は広告付き版の「追跡なし」申告を確定できず、有効化・審査提出は保留。** 採用中のGoogle Mobile Ads 13.0.0とUMP 3.1.0、STEP03.8.3の統合レポート、今回のRelease同梱マニフェストを照合。どちらのSDKも `NSPrivacyTrackingDomains` の列挙とトップレベルの `NSPrivacyTracking` の指定はなかった。一方、Mobile AdsのDevice IDは項目単位でTracking YES／Linked YES。GoogleはATT未許可時にIDFAを送信しないと説明するが、公開のデータ開示ではIDFA以外のアプリ・開発者範囲の識別子も処理し得る。追跡ドメイン列挙なし・非パーソナライズ・RDP・Publisher first-party ID無効は、ATTなしで許容される用途だけが残ることの根拠には足りない。報告した差分は追跡が実測されたという判定ではない。SDK宣言は変更しない。 [GoogleのATTとIDFA](https://developers.google.com/admob/ios/privacy/idfa) [Googleのデータ開示](https://developers.google.com/admob/ios/privacy/data-disclosure) [Appleの追跡ドメイン宣言](https://developer.apple.com/documentation/bundleresources/app-privacy-configuration/nsprivacytrackingdomains) [Appleの追跡定義](https://developer.apple.com/app-store/app-privacy-details/)

- **解消する作業**。採用するSDKの版・管理画面の実効設定・許可する需要経路を一つに絞り、Apple定義の広告測定等で他社データと結合したりデータブローカーへ共有したりするDevice ID用途がないことを、適用できる提供元の公開仕様等で確認する。それでも説明できなければ、広告需要・配信方式をさらに制限するか、根拠を確認できるSDK／配信方式へ切り替える。個別問い合わせや全通信の実測は必須条件としない。必要時は、公式テスト広告で疑問に該当する処理のみ確認する。
- **審査前の残件**。年齢不明者を含む実配信対象と地域の保護条件を確定し、確認できない範囲の広告要求を開始前に停止できるようにする。現在のアプリは年齢や位置を取得せず、年齢・地域を独自に検知して開始前に切り分ける機能もない。欧州フォームの公開状態・パートナー差を確認し、実機で報告経路と広告の個別情報を確認する。広告付きの最終アーカイブでプライバシーレポートを再生成し、STEP03.8.4の申告・日英草案を実構成で確定する。ATTなしで実際に追跡する需要は承認しない。
- **公開後の確認**。指示どおり、 `app-ads.txt` による所有権確認とAdMobのApp readiness審査は公開後の確認事項として管理する。審査の完了までは配信が制限され得る。これらをApple申告や広告導線の審査前確認と混同しない。 [AdMobのApp readiness](https://support.google.com/admob/answer/10564477)

本番広告の有効化、ポリシー公開、外部設定変更、審査提出、pushは行っていない。

## STEP03.10 Ver.1.2公開候補とVer.1.2.1広告開発の分離

### Git・開発範囲

| 版 | ブランチ・基点 | 範囲 |
|---|---|---|
| Ver.1.2（ビルド4）、広告なし公開候補 | `release/prekuji-v1.2`。公開版Ver.1.1の `v1.1.0` と同じ `main`（`a2b029d`）から分岐 | ホームの常設ポリシーリンクとバージョン・ビルド設定を適用。iOS 17.0、製品Bundle ID、日英ポリシーURL、抽選・履歴・QRとSwiftData保存形式を維持。アプリターゲットに広告・UMP導線、初期化、広告plist、SwiftPM参照・ロックファイルを含めない。 |
| 将来のVer.1.2.1、広告導入候補 | `feature/prekuji-admob-update` の保存コミット `660e104` | 広告・UMP実装、Debug検証、依存関係、過去の検証記録とSTEP03.9.3までの作業差分を保持。本番広告は無効のまま。今後の再開時に、公開されたVer.1.2の製品差分を適用し、Ver.1.2.1と未使用ビルド番号を設定する。 |

公開用のビルド4は未アップロードの前提で維持。App Store Connectの同版に同じ番号が使われていないことを提出前に確認する。広告開発側のアーカイブも1.2（4）と表示されるため、提出候補のファイル名・ブランチ・内容を照合する。広告開発ブランチ、main、サイトmainをpush・マージしていない。

### 公開候補の検証

| 項目 | 結果 |
|---|---|
| Debug・Release・アーカイブ | **PASS**。Debugシミュレーター用ビルドと実機向けReleaseアーカイブが成功。 `~/Library/Developer/Xcode/Archives/2026-12-31/GiftExchange-1.2-4-STEP0310-NoAds.xcarchive` に保存。製品ID `com.develop.tokiwa.GiftExchange`、1.2（4）、最低iOS 17.0。アーカイブはApple Development署名。App Store配布用署名・書き出しとアップロードは未実施。 |
| 広告SDK・設定の除外 | **PASS**。Debugとアーカイブの実行バイナリ、組み込みフレームワーク、Info.plistを照合。Google Mobile Ads、UMP、広告ID、SKAdNetwork、ATT説明キー、広告・UMPのDebug設定を検出せず、Releaseのリンク対象はAppleのシステムライブラリのみ。パッケージ参照・ロックファイル、広告初期化・関連設定も公開ブランチにない。 |
| 統合プライバシーレポート | **生成対象なし**。Xcode Organizerで2026年12月31日の広告なしアーカイブを選び Generate Privacy Report を実行すると、アーカイブに `PrivacyInfo.xcprivacy` がない旨の表示。PDFは出力されなかった。アプリバンドル内に同ファイルがないことは別途確認済み。申告案は、第三者SDKのないアーカイブと、端末内保存・任意のQR共有・外部Safariリンクの実装から判断した。旧広告版の統合PDFはVer.1.2の証拠に転用しない。 [Xcodeのプライバシーレポート](https://developer.apple.com/documentation/bundleresources/describing-data-use-in-privacy-manifests) |
| Ver.1.1からの更新・履歴 | **PASS（隔離シミュレーター）**。iOS 26.4の別Bundle IDに隔離の試験データを複製し、公開タグのVer.1.1（3）を起動後、Ver.1.2（4）を削除せず上書き。更新前後でグループ1、参加者3、結果3の全行が一致。履歴から既存結果とQR表示を開けた。App Store配信版から実機で上書きする試験は未実施。 |
| 抽選・QR・OS | **PASS（今回の差分と既存証拠）**。iOS 26.4で保存済み3人グループを再抽選し、全員結果を表示。結果データが置換され、行数と再起動後のデータを確認。QR表示と、シミュレーターのQR読取り画面でカメラ利用不可案内を確認。抽選ロジック・SwiftDataモデル・QR形式・カメラ実装は公開タグと同一。実機の正常／無効QRと権限操作はVer.1.1の確認結果を再利用し、Ver.1.2での再実施はしていない。iOS 17.5で起動確認済み。iOS 17.0〜17.4の直接実行は未確認。 |
| ポリシーリンク | **PASS**。更新後のホームからSafariで現行の日英ポリシーを表示。URLは維持し、公開準備中の本文とは区別。 |

### 日英ポリシーとApp Store Connect入力案

サイトの公開元 `6ce3a8b` から `feature/prekuji-v1.2-no-ads-policy` を分岐し、候補 `e592f65` で `prekuji/privacy.html` のみを変更した。公開版Ver.1.1／Ver.1.2を対象とし、広告・広告同意管理・外部利用状況解析なしを日英で記載。端末内保存・カメラ・QR・削除・問い合わせ情報の既存説明を維持。KSasaki Apps・`support@ksappworks.com` を維持した。DangoStackと `app-ads.txt` の差分なし。日英アンカー・内部リンク・両メール宛先を検証し、WebKitの320／390／1280pxで横はみ出しなし。改定日は実際の公開日に置き換える。候補は未公開で、復元用のGit差分を `~/Library/Application Support/KSasaki Apps/Prekuji/Private/prekuji-v1.2-no-ads-policy-STEP0310.patch` に保存した。既存の広告用草案も非公開保管のまま。

| App Store Connectの入力欄 | Ver.1.2広告なしの入力案 |
|---|---|
| アプリのプライバシー | **「このアプリからデータを収集しません」**。第三者広告・解析SDKはなく、抽選・履歴は端末内、QR共有は利用者の操作、ポリシーリンクはSafariに遷移。アプリの申告として関連付け・追跡データの入力なし。任意の問い合わせメールの取扱いはポリシーで明示。最終提出ビルドが検証済みアーカイブと同じ構成であることを確認して入力する。 [Appleのデータ収集の定義](https://developer.apple.com/app-store/app-privacy-details/) |
| プライバシーポリシーURL | [https://ksasaki-gh.github.io/prekuji/privacy.html](https://ksasaki-gh.github.io/prekuji/privacy.html) |
| サポートURL | [https://ksasaki-gh.github.io/prekuji/support.html](https://ksasaki-gh.github.io/prekuji/support.html) |
| マーケティングURL | [https://ksasaki-gh.github.io/prekuji/](https://ksasaki-gh.github.io/prekuji/) |
| このバージョンの最新情報（日本語） | ホーム画面からプライバシーポリシーを確認できるようになりました。 |
| このバージョンの最新情報（英語メタデータを使用する場合） | You can now open the privacy policy from the home screen. |
| 審査メモ案 | Ver.1.2は広告を使用せず、広告SDKも含みません。ホームの「プライバシーポリシー」からWebページを確認できます。 |

承認後、Web候補に実際の改定日を入れ、公開URLの日英版を確認してから、同じ範囲の申告・メタデータと広告なしのアーカイブを使って提出する。配布署名・書き出し、ビルド番号、実機での更新・QR読み取りは最終確認事項。ポリシー公開、push、アップロード、審査提出は実施していない。

### Ver.1.2.1への引継ぎ

- 広告なしのVer.1.2公開を先行する。既存の広告実装を戻すのは広告開発ブランチで行う。公式テスト広告と本番承認フラグを維持し、Device IDの追跡用途、年齢不明・対象地域の停止、拒否・撤回後の制限、欧州メッセージのパートナー数差、広告情報・報告の実機確認、申告・日英ポリシー・最終アーカイブの整合はVer.1.2.1で解消する。 `app-ads.txt` の所有権確認とAdMob配信準備審査も広告導入の確認項目として引き継ぐ。
- 共通標準には、広告あり／なしの製品スコープ分離、バイナリとパッケージ除外の確認、版・アーカイブとポリシーの対応、テスト用識別子と同意信号の保護、ローカルと公開の証拠の記録を含める。DangoStackへは、広告導入の評価と提供する機能に応じた確認手順を別工程で展開し、今回のリリース分離に伴うサイト・アカウント共通設定の変更は行わない。

## STEP04 公開情報確定・最終ビルド

基点は広告なしの `release/prekuji-v1.2`、製品コミット `24b567b`。STEP03.10のビルド、更新、抽選、履歴、QR、ポリシーリンクの検証を再利用した。製品コード、抽選ロジック、保存・QR形式、広告開発側は変更しない。

### Required Reason API・配布成果物

- **Required Reason APIは対象使用を検出せず**。Appleの対象カテゴリであるファイルタイムスタンプ、起動時刻、空き容量、アクティブなキーボード、UserDefaultsについて、本体ソースとRelease実行ファイルの参照シンボルを確認。アプリ内の第三者フレームワークもなく、プライバシーマニフェストを追加する必要はないと判断。STEP03.10でOrganizerに統合レポートの生成対象なしと表示された結果と整合する。 [AppleのRequired Reason API](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api)
- **ビルド番号4は使用可能と判断**。App Store Connectのプレくじ（App Store ID `6767099150`）で、iOS 1.2は「提出準備中」。TestFlightの「ビルドのアップロード」には1.1（3）、1.0（2）、1.0（1）の3件があり、1.2またはビルド4の登録・処理中は見当たらなかった。1.2（4）を維持し、管理画面は読み取りのみ。 [Appleのビルドとメタデータの確認手順](https://developer.apple.com/help/app-store-connect/manage-builds/view-builds-and-metadata)
- **App Store配布用書き出し PASS**。2026年12月31日の `GiftExchange-1.2-4-STEP0310-NoAds.xcarchive` を再利用し、Xcodeの `-exportArchive` で `method=app-store-connect`、`destination=export`、ビルド番号の自動管理なしで書き出した。アーカイブ自体は開発署名、エクスポートしたIPAはApple Distribution署名。署名検証に成功し、製品Bundle ID `com.develop.tokiwa.GiftExchange`、1.2（4）、最低iOS 17.0、App Store用プロビジョニング、`get-task-allow=false`、広告SDK・広告設定・ATT説明キーなしを確認した。
- IPAは `~/Library/Application Support/KSasaki Apps/Prekuji/Private/GiftExchange-1.2-4-STEP04-AppStore.ipa`。SHA-256 `9edac5f47ceee5170d5076072136dc9b517652e28845d73c64c0a89403b9d073`。TestFlightへのアップロードとApple側でのビルド処理は未実施。

### 日英ポリシー公開と公開後確認

2027年1月1日（JST）を改定日として、サイトの `prekuji/privacy.html` のみを `e64d97c` までmainに早送りし、サイトmainをpushした。Pagesの公開は同日09:17:31 JSTに完了。Ver.1.1／Ver.1.2公開版が広告配信、広告同意管理、外部利用状況解析を使用しないことを日英で記載し、KSasaki Apps、問い合わせ先、端末内保存・QR共有・削除の説明を維持。 [公開ポリシー](https://ksasaki-gh.github.io/prekuji/privacy.html) [公開コミット](https://github.com/ksasaki-gh/ksasaki-gh.github.io/commit/e64d97cac5cf6e049e1a55174a4630f14a381c7e)

公開後、ポリシー・サポートはHTTP 200。ポリシー本文と改定日は公開コミットのバイトと一致し、日英両方とサポートページのメール宛先が `support@ksappworks.com` であることを確認した。テストメールは送信していない。DangoStackの紹介・ポリシー・サポート、旧ルートページ、`app-ads.txt` は公開前とバイト単位で一致。

### App Store Connect入力内容

| 欄 | 入力案・照合結果 |
|---|---|
| バージョン・ビルド | 1.2（4）。TestFlightで処理後、最終提出時にこのビルドを選ぶ。 |
| アプリのプライバシー | 「このアプリからデータを収集しません」。現行公開申告と広告なしの提出候補に一致。 |
| プライバシーポリシー・サポート・マーケティング | [ポリシー](https://ksasaki-gh.github.io/prekuji/privacy.html)、[サポート](https://ksasaki-gh.github.io/prekuji/support.html)、[紹介](https://ksasaki-gh.github.io/prekuji/)。現行入力と一致。 |
| このバージョンの最新情報 | 「ホーム画面からプライバシーポリシーを確認できるようになりました。」 |
| 審査メモ | 「Ver.1.2は広告を使用せず、広告SDKも含みません。ホームの『プライバシーポリシー』から公開ページを確認できます。QR読み取りはカメラを使用します。」 |

### TestFlight実機確認チェックリスト

1. 配布IPAをアップロードし、App Store Connectで **1.2（4）** の処理完了を確認する。必要なら輸出コンプライアンスを実態に沿って回答し、内部テスターに配布する。広告開発用の同番号の旧アーカイブを選ばない。
2. 実機の公開版1.1（3）で試験用グループ、参加者、抽選結果を控え、アプリを削除せずTestFlight版へ更新する。対象のグループ、参加者、旧結果を開き、アプリ終了・再起動後も履歴が残ることを確認する。利用中のデータは削除しない。
3. 試験用グループで抽選・再抽選し、結果の表示と履歴保存を確認する。既に共有されたQRには旧結果が残ることを考慮し、再抽選後の結果を確認する場合は新しいQRを表示する。
4. 別の画面に結果QRを表示し、実機で読み取る。無効なQRでエラーを確認後、そのまま正常なQRを読む。カメラ拒否時の案内、再許可後の復帰、画面離脱後の停止を確認する。
5. ホームに広告・同意フォームが表示されず、プライバシーポリシーリンクから日英ページ（改定日2027-01-01）が開くことを確認する。サポートメールの宛先を確認する。iOSのバージョン・機種・各判定を記録する。

実機確認後に審査提出とアプリ本体のmainへのマージを判断する。アプリ本体のpush、審査提出、TestFlightアップロードは今回行っていない。

## STEP05 TestFlight内部配布・実機確認

対象は広告なしのVer.1.2（ビルド4）、製品コミット `24b567b`、ブランチ `release/prekuji-v1.2`。STEP04で書き出した配布用IPAのSHA-256が記録値と一致することを確認した。

| 配布項目 | 状態 |
| --- | --- |
| IPAのアップロード | 2027-01-01 13:10（JST）に、プレくじの開発者アカウントでTransporterから配信完了。App Store ID `6767099150`、Ver.1.2（ビルド4）を照合。 |
| Apple側の処理・警告 | 処理後、Transporterに「このアプリは内部テストの準備ができています」と表示。警告1件（90725）。iOS 26.4 SDKでビルドされており、2027年4月以降はApp Store Connectへのアップロード・配布提出にXcode 27以降のiOS 27 SDK以降が必要。今回のアップロードと処理は完了。 |
| TestFlight内部テストの利用可否 | Transporterで準備完了を確認。開発者がTestFlight版1.2（4）で実機検証を完了。内部グループへの割り当ての詳細は未確認。 |

### 開発者による実機検証結果

開発者報告により全9項目PASS。公開版1.1からTestFlight版1.2（4）への更新を確認した。試験日・端末・iOSバージョンの詳細は報告に記載なし。

| 確認項目 | 判定 |
| --- | --- |
| Ver.1.1からの更新時に既存データを保持 | PASS |
| 新規グループ作成・参加者登録 | PASS |
| 抽選・再抽選 | PASS |
| 再起動後の履歴保持 | PASS |
| 正常なQRコードの読み取り | PASS |
| 無効なQRコードからの復帰 | PASS |
| カメラ権限の拒否・再許可 | PASS |
| 広告なしのホーム画面 | PASS |
| プライバシーポリシーリンク | PASS |

iOS 17.0〜17.4の直接実行は未確認。開発者承認によりSTEP06へ進む。

## STEP06 App Store審査提出

| 項目 | 承認された値 |
| --- | --- |
| 提出対象 | iOS 1.2（ビルド4）、App Store ID `6767099150`、製品コミット `24b567b` |
| アプリのプライバシー | このアプリからデータを収集しません |
| ストアのURL | [プライバシーポリシー](https://ksasaki-gh.github.io/prekuji/privacy.html)、[サポート](https://ksasaki-gh.github.io/prekuji/support.html)、[マーケティング](https://ksasaki-gh.github.io/prekuji/) |
| 配信地域 | 公開版Ver.1.1の設定を維持 |
| リリース方法 | 審査承認後の自動リリース |
| このバージョンの最新情報 | ホーム画面からプライバシーポリシーを確認できるようになりました。 |
| 審査メモ | ホーム画面に「プライバシーポリシー」へのリンクを追加しました。今回のビルドには広告SDKが含まれていません。 |

App Store Connectでビルド4を選択し、最新情報と審査メモを保存した。データ収集なしのプライバシー申告、指定の3つのURL、承認後の自動リリースを照合した。配信設定は148地域が配信可能、27地域が配信不可で、公開版の設定を維持した。審査提出には指定の日本語プライバシーポリシーURLの更新も含まれた。

**2027-01-01 14:27（JST）に提出。受付時のステータスは「審査待ち」**。提出詳細にiOS 1.2（4）が表示されていることを確認した。 [App Review提出記録](https://appstoreconnect.apple.com/apps/6767099150/distribution/reviewsubmissions/details/5970fb91-1a12-4d52-90af-b8e167352aa5)

mainへのマージ、push、リリースタグ作成は公開確認後に行う。

### 広告導入版Ver.1.3への引継ぎ

広告導入版の予定バージョンはVer.1.3とする。以前のVer.1.2.1表記は当時の計画を示す。

- AdMob広告導入の残件。広告同意、年齢保護、追跡の申告、公開ポリシー、最終アーカイブ、app-ads.txtの所有権確認と配信準備審査を引き継ぐ。
- 設定・アプリ情報画面の追加と、プライバシーポリシーリンクの配置変更。アプリ内から容易にアクセスできる導線を維持する。
- 2人組の相互交換を避ける抽選仕様を改善候補とし、参加人数や候補が成立しない条件を仕様化する。
- 開発資産の標準化とDangoStackへの水平展開を引き継ぐ。2027年4月以降の提出に向けたXcode 27以降への移行も記録する。

## STEP07 App Store公開確認・開発完了

広告なしのVer.1.2（ビルド4）の公開を確認し、Ver.1.2の開発を完了した。

| 項目 | 結果 |
| --- | --- |
| 実機検証 | STEP05で、公開版Ver.1.1からの更新時のデータ保持を含む9項目がPASS。iOS 17.0〜17.4での直接実行は未確認。 |
| 審査提出 | 2027-01-01 14:27（JST）。App Store Connectの提出記録はiOS 1.2（4）、提出ID `5970fb91-1a12-4d52-90af-b8e167352aa5`。 |
| 公開結果 | 2027-01-02 11:47:36（JST）。日本のApp StoreとApple Lookup APIでVer.1.2を確認。公開ページのバージョン表示とApp Store Connectの提出記録を照合してビルド4に対応付けた。 |
| 掲載情報 | 「ホーム画面からプライバシーポリシーを確認できるようになりました。」、データの収集なし、iOS 17.0以降を確認。App Store ID `6767099150`、Bundle ID `com.develop.tokiwa.GiftExchange`。 |
| 掲載リンク | [プライバシーポリシー](https://ksasaki-gh.github.io/prekuji/privacy.html)、[サポート](https://ksasaki-gh.github.io/prekuji/support.html)、[マーケティング](https://ksasaki-gh.github.io/prekuji/) が日本の掲載ページに反映され、いずれもHTTP 200。 |
| ソースとリリースタグ | STEP04で書き出し、STEP05でアップロードしたIPAの製品コミットは `24b567b40de01384788c2b187e8ba9c7b4cd79f6`。`v1.2.0` は当該製品コードと公開記録を含むmainのリリースコミットを指す。提出時のコミットとの差分はこの管理文書のみ。 |

[日本のApp Store掲載ページ](https://apps.apple.com/jp/app/id6767099150) · [Apple Lookup API](https://itunes.apple.com/lookup?id=6767099150&country=jp)

広告開発は `feature/prekuji-admob-update` の `660e104` を保全し、Ver.1.3へ引き継ぐ。次期版の対象はAdMob導入の残件、設定・アプリ情報画面、プライバシーポリシーリンクの配置変更、2人組の相互交換を避ける抽選仕様の検討、開発資産の標準化、DangoStackへの水平展開。2027年4月以降の提出にはXcode 27以降への移行が必要。
