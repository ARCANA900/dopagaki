import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'background_audio_service.dart';
import 'museum_controller.dart';

void showCenterFrontNotice(
  BuildContext context,
  String message, {
  int seconds = 2,
}) {
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) {
    return;
  }

  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (ctx) => IgnorePointer(
      child: Material(
        color: Colors.transparent,
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 28),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF141422).withOpacity(0.96),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFF00F0FF),
                width: 1.6,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.75),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.45,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  overlay.insert(entry);
  Timer(Duration(seconds: seconds), () {
    if (entry.mounted) {
      entry.remove();
    }
  });
}

class GuideRuleItem {
  final int number;
  final String title;
  final String summary;
  final String body;
  final List<String> imageAssets;

  const GuideRuleItem({
    required this.number,
    required this.title,
    required this.summary,
    required this.body,
    required this.imageAssets,
  });
}

const List<GuideRuleItem> kGuideRules = [
  GuideRuleItem(
    number: 1,
    title: 'その1：ボタンの登録と設定',
    summary: '音源の配置、着せ替え、区間・音量・DJ・ドパガキ設定',
    body:
        '1. ボタンの登録\n'
        '・タブの「配置」ボタンを押すと、端末の音声ファイルや、SHOPで購入済みの着せ替えボタンから音源を登録できます。\n'
        '・着せ替えボタンは音量のみを調整でき、それ以外の音源はボタン名や再生区間、音量などを設定できます。\n\n'
        '2. 設定画面の開き方\n'
        '・ボタン下の名札をダブルタップすると設定画面が開きます。\n'
        '・着せ替えボタンやリバイバルのクリップは音量調整（およびボタン削除）が可能です。\n\n'
        '3. 再生区間・ドパガキ・DJ設定\n'
        '・通常ボタンでは再生開始〜終了位置を指定でき、「ドパガキ機能（ランダム再生）」をONにすると指定区間内でランダムな位置から再生されます。\n'
        '・DJモードのボタンでは「押している間」または「指定時間再生（最大で開始〜終了位置の長さ）」を選べます。\n\n'
        '4. 並べ替え\n'
        '・通常系モードではボタンを長押ししてドラッグすることで位置を入れ替えられます。',
    imageAssets: [
      'assets/images/rule_0101.jpg',
      'assets/images/rule_0102.jpg',
      'assets/images/rule_0103.jpg',
    ],
  ),
  GuideRuleItem(
    number: 2,
    title: 'その2：タブの説明',
    summary: 'タブ名の変更、追加、モード別のタブとボタン数、列表示',
    body:
        '1. タブ名の変え方\n'
        '・タブをダブルタップすると「タブ名を変更」ダイアログが開きます。\n'
        '・新しい名前を入力して「変更」を押すと反映・保存されます（空白のみの場合は変更されません）。\n\n'
        '2. タブの増やし方\n'
        '・タブバー右端の「+」をタップすると追加ダイアログが開きます。\n'
        '・通常系・DJモードでは名前を入力し、「広告で追加」または「購入で追加」で増やせます（名前が空欄だと追加されません）。\n'
        '・リバイバルモードでは「購入して追加」で新しいタブを追加できます（最大12個、1タブあたり最大12クリップ保存可）。\n\n'
        '3. モード別のタブとボタン数\n'
        '・通常モード系は初期タブ「メイン展示」、DJモードは初期タブ「DJフロア1」で、1タブあたりのボタン枠は広告や購入で最大20枠まで拡張できます。\n'
        '・リバイバルモードは初期タブ「リバイバル1」で、最大12タブ・各タブ最大12クリップまで扱えます。\n\n'
        '4. タブ別の列表示\n'
        '・「列」ボタンから「2列」「3列」「4列」を選べ、列数はタブごとに個別保存されます。',
    imageAssets: [
      'assets/images/rule_0201.jpg',
      'assets/images/rule_0202.jpg',
      'assets/images/rule_0203.jpg',
    ],
  ),
  GuideRuleItem(
    number: 3,
    title: 'その3：選択削除',
    summary: '複数選択してまとめて削除する手順',
    body:
        '1. 選択削除モードに入る\n'
        '・「選択削除」ボタンを押すと選択削除モードになります。\n'
        '・何も選択しないまま「選択削除」を押した場合はキャンセルされます。\n\n'
        '2. 削除したい項目を選ぶ\n'
        '・削除したいボタンやリバイバルクリップをタップしてチェックを入れます（複数選択してまとめて消せます）。\n\n'
        '3. 確認して削除する\n'
        '・選択後に削除実行を押すと確認ダイアログが表示され、「はい」を選ぶと選択した項目が削除されます。',
    imageAssets: [
      'assets/images/rule_0301.jpg',
    ],
  ),
  GuideRuleItem(
    number: 4,
    title: 'その4：録音とクリップ',
    summary: '録音〜切り抜き範囲の調整・試聴とリバイバル保存',
    body:
        '1. 録音の開始・60秒連続タイムログ・停止\n'
        '・「録音」を押すと再生中の音が止まり、録音状態に切り替わります（鳴らしたボタンや再生区間がタイムログとして記録されます）。\n'
        '・60秒で自動停止せずそのまま続けられ、60秒を超えた分は古い記録が押し出されて直近60秒のタイムログが保たれます。\n'
        '・「停止」を押すと録音が終了します。\n\n'
        '2. 切り抜き画面での範囲調整と試聴\n'
        '・停止後に開く切り抜き画面で、記録された時間軸から最大15秒まで切り抜き区間（開始〜終了）を指定できます。\n'
        '・「区間を試聴」やスライダー操作で、指定した区間の鳴り方を確認できます。\n\n'
        '3. 保存先タブ・クリップ名の指定とリバイバル保存\n'
        '・リバイバルタブが複数ある場合は保存先タブを選べます（1タブあたり最大12クリップまで保存可能で、満タンのタブは選択できません）。\n'
        '・クリップ名を入力（任意・未入力なら初期名が自動付与）して保存すると、リバイバルモードに保存・展示されます。',
    imageAssets: [
      'assets/images/rule_0401.jpg',
      'assets/images/rule_0402.jpg',
    ],
  ),
  GuideRuleItem(
    number: 5,
    title: 'その5：単発モード',
    summary: '再生中の音を自動で止めてタップした音だけを単独再生',
    body:
        '1. モードの切り替え方\n'
        '・上部のモードバーから「単発切替」をタップして選択します（長押しでモード説明を確認できます）。\n\n'
        '2. 基本の鳴らし方（単独再生）\n'
        '・ボタンを押すと、再生中の音を自動で止め、タップした音だけを単独再生します。\n\n'
        '3. ドパガキ機能との組み合わせ\n'
        '・ランダム再生ONで指定区間内のランダム位置からテンポよく再生できます。',
    imageAssets: [
      'assets/images/rule_0501.jpg',
    ],
  ),
  GuideRuleItem(
    number: 6,
    title: 'その6：同時モード',
    summary: '最大5つまで同時に重ねて再生し、個別に停止または一括停止',
    body:
        '1. モードの切り替え方\n'
        '・上部のモードバーから「同時(5)」をタップして選択します（長押しでモード説明を確認できます）。\n\n'
        '2. 重ね再生の仕組み（最大5つまで）\n'
        '・複数のボタンを続けてタップすると、最大5つまで同時に重ねて再生できます。\n\n'
        '3. 再生中の音の止め方\n'
        '・再生中のボタンをタップして個別に停止、または「停止」ボタンで一括停止できます。',
    imageAssets: [
      'assets/images/rule_0601.jpg',
    ],
  ),
  GuideRuleItem(
    number: 7,
    title: 'その7：タイマーモード',
    summary: '間隔調整とランダム・巡回・1曲リピートの自動再生',
    body:
        '1. モードの切り替え方と間隔調整\n'
        '・上部のモードバーから「自動タイマー」をタップして選択します（長押しでモード説明を確認できます）。\n'
        '・時間経過で自動的にボタンが切り替わります。スライダーで自動再生の間隔（3秒〜120秒）を調整可能です。\n'
        '・モード切替・間隔やパターン変更・ボタン登録/設定では鳴らず、ボタンをタップしてから自動再生がスタートします。\n\n'
        '2. 3つの再生パターン\n'
        '・右側のボタンで「ランダム」「巡回」「1曲リピート」を切り替えられます（長押しで説明ダイアログを表示）。\n'
        '・ランダム：現在のタブから重複なしで自動再生します（2度続けて同じボタンにならないように選びます）。\n'
        '・巡回：現在のタブのボタンを順番に再生し、最後までいったら先頭へ戻ります。\n'
        '・1曲リピート：直前に押した1つのボタンを繰り返し自動再生します。\n\n'
        '3. 切り替え時の挙動\n'
        '・パターン切替時は再生中の音が止まり、次の操作から適用されます（選択削除中は自動再生されません）。',
    imageAssets: [
      'assets/images/rule_0701.jpg',
      'assets/images/rule_0702.jpg',
    ],
  ),
  GuideRuleItem(
    number: 8,
    title: 'その8：SHOPと着せ替え',
    summary: '着せ替えSHOPの開き方・試聴回数制限と配置・設定',
    body:
        '1. 着せ替えSHOPの開き方\n'
        '・タイトル画面やメイン画面上部の「SHOP」から開けます。\n\n'
        '2. 試聴の仕組みと回数制限（1日3回まで）\n'
        '・SHOP内の猫ボタンをタップすると試聴できます。\n'
        '・1アイテムにつき1日あたり最大3回まで試聴でき、「残3/3回」のように残り回数が表示されます（日付が変わるとリセットされます）。\n\n'
        '3. 配置時の選択と配置済みボタンの設定\n'
        '・通常タブやDJタブの「配置」＞「着せ替えから選ぶ」から購入済みアイテムを選んで配置できます。\n'
        '・配置済みの着せ替えボタンは、名札ダブルタップの設定画面から音量調整（およびボタン削除）ができます。',
    imageAssets: [
      'assets/images/rule_0801.jpg',
    ],
  ),
  GuideRuleItem(
    number: 9,
    title: 'その9：DJモード',
    summary: 'DJモードの切替とホールド再生・指定時間再生・スライド演奏',
    body:
        '1. DJモードの切り替え方\n'
        '・上部のモードバーから「DJモード」をタップすると切り替わり、DJ専用タブ一覧が表示されます。\n\n'
        '2. 2つの再生タイプとスライド演奏\n'
        '・押している間（ホールド）：触れている間だけ音が鳴り、離すと止まります。\n'
        '・指定時間再生：タッチすると設定した時間ぶん独立して重ね再生され、指を滑らせて通過したボタンでも次々と連続再生できます。',
    imageAssets: [
      'assets/images/rule_0901.jpg',
    ],
  ),
  GuideRuleItem(
    number: 10,
    title: 'その10：リバイバルモード',
    summary: 'リバイバルタブの切替・クリップ再生・タブと保存枠の管理',
    body:
        '1. リバイバルモードの切り替え方\n'
        '・上部のモードバーから「リバイバル」をタップすると切り替わり、リバイバル専用タブ一覧（「リバイバル1」など）が表示されます。\n'
        '・他のモードで録音・切り抜き保存した「15秒の奇跡」クリップがここに展示されます。\n\n'
        '2. クリップの再生\n'
        '・展示されているクリップのボタンをタップすると再生されます。\n'
        '・再生中のクリップをもう一度タップすると再生が止まります（または別のクリップをタップすると切り替わります）。\n\n'
        '3. リバイバルタブの管理と保存枠\n'
        '・タブバー右端の「+」から新しいリバイバルタブを購入して追加できます（最大12タブまで）。\n'
        '・1タブあたり最大12クリップまで保存でき、タブのダブルタップで名前変更、右上の「列」ボタンで列数変更ができます。',
    imageAssets: [
      'assets/images/rule_1001.jpg',
    ],
  ),
  GuideRuleItem(
    number: 11,
    title: 'その11：コンサートモード',
    summary: 'チケット（3日期限）で入場し、ZIPダウンロードで楽しむ期間限定モード',
    body:
        '1. チケットと入場\n'
        '・広告視聴でチケットを1枚入手でき、有効期限は3日間です。コンサート入場時に1枚消費します。\n'
        '・チケット売り場から広告でチケットを入手し、コンサートを選びます。\n\n'
        '2. ダウンロードと注意事項\n'
        '・保存先にZIPがある場合はZIP名（コンサート名）とファイル容量を表示してダウンロードを確認します。\n'
        '・コンサートは期間限定の為、開催の終了次第、今回のデータは消去されます。コンサート毎に追加パッチをダウンロードする必要があります。(※)購入した着せ替えは残ります。\n'
        '・保存先に該当タブのZIPがない場合はコンサート終了とみなし、該当タブ・データは消去されます。\n\n'
        '3. 画面とボタン操作\n'
        '・タブ名はZIP名、ボタンは2列固定で、タップすると単発再生＋ON/OFF着せ替え（concert_normal.png / concert_active.gif）が切り替わります。\n'
        '・ボタン名変更・移動・タブ名変更や、列数/停止ボタン行はありません。タブ下右側のスイッチでステージGIF（複数時は02-03繰り返し）の表示/折りたたみを切り替えられます。',
    imageAssets: [],
  ),
];

List<GuideRuleItem> localizedGuideRules(AppLanguage lang) {
  if (lang == AppLanguage.ja) return kGuideRules;
  switch (lang) {
    case AppLanguage.en:
      return const [
        GuideRuleItem(
          number: 1,
          title: 'Rule 1: Register & Configure Buttons',
          summary: 'Place audio, costumes, range, volume, DJ & Dopagaki settings',
          body:
              '1. Registering Buttons\n'
              '- Tap "Place" to register audio files from your device or purchased Costume buttons from SHOP.\n'
              '- Costume buttons allow volume adjustment only; standard buttons let you set title, playback range, and volume.\n\n'
              '2. Opening Settings\n'
              '- Double-tap the name label under a button to open settings.\n\n'
              '3. Range, Dopagaki & DJ Settings\n'
              '- Standard buttons support Start/End range and "Dopagaki (Random Start)" within the range.\n'
              '- DJ buttons support "Hold" or "Timed Playback".\n\n'
              '4. Reordering\n'
              '- Long-press and drag buttons in standard modes to swap positions.',
          imageAssets: [
            'assets/images/rule_0101.jpg',
            'assets/images/rule_0102.jpg',
            'assets/images/rule_0103.jpg',
          ],
        ),
        GuideRuleItem(
          number: 2,
          title: 'Rule 2: Tabs & Columns',
          summary: 'Rename tabs, add tabs, capacity limits & column layout',
          body:
              '1. Renaming Tabs\n'
              '- Double-tap a tab to rename it.\n\n'
              '2. Adding Tabs\n'
              '- Tap "+" at the right end of the tab bar to add a tab via ad or purchase.\n\n'
              '3. Capacity\n'
              '- Standard & DJ tabs expand up to 20 slots; Revival supports up to 12 tabs with 12 clips each.\n\n'
              '4. Columns\n'
              '- Choose 2, 3, or 4 columns per tab using the "Cols" button.',
          imageAssets: [
            'assets/images/rule_0201.jpg',
            'assets/images/rule_0202.jpg',
            'assets/images/rule_0203.jpg',
          ],
        ),
        GuideRuleItem(
          number: 3,
          title: 'Rule 3: Multi-Select Delete',
          summary: 'Select multiple buttons or clips to delete together',
          body:
              '1. Enter Select Delete Mode\n'
              '- Tap "Select Del" to enter selection mode.\n\n'
              '2. Choose Items\n'
              '- Tap buttons or clips to check them.\n\n'
              '3. Confirm Deletion\n'
              '- Tap the delete count button and confirm to delete selected items.',
          imageAssets: ['assets/images/rule_0301.jpg'],
        ),
        GuideRuleItem(
          number: 4,
          title: 'Rule 4: Recording & Clipping',
          summary: 'Record up to 60s timeline, trim up to 15s & save to Revival',
          body:
              '1. Recording\n'
              '- Tap "Rec" to log button triggers over a rolling 60-second timeline, then tap "Stop".\n\n'
              '2. Trimming & Preview\n'
              '- Select up to 15 seconds in the clipping screen and preview the segment.\n\n'
              '3. Save to Revival\n'
              '- Pick a destination Revival tab and save your clip.',
          imageAssets: [
            'assets/images/rule_0401.jpg',
            'assets/images/rule_0402.jpg',
          ],
        ),
        GuideRuleItem(
          number: 5,
          title: 'Rule 5: Single Mode',
          summary: 'Stops active audio and plays only the newly tapped button',
          body:
              '1. Switching\n'
              '- Select "Single" from the top mode bar (long-press any button or tab for help).\n\n'
              '2. Playback\n'
              '- Tapping a button stops the current sound and plays the tapped one alone.',
          imageAssets: ['assets/images/rule_0501.jpg'],
        ),
        GuideRuleItem(
          number: 6,
          title: 'Rule 6: Multi Mode (5)',
          summary: 'Layer up to 5 sounds simultaneously',
          body:
              '1. Layering\n'
              '- Tap up to 5 buttons to layer sounds simultaneously.\n\n'
              '2. Stopping\n'
              '- Tap an active button to stop it individually, or tap "Stop" to stop all.',
          imageAssets: ['assets/images/rule_0601.jpg'],
        ),
        GuideRuleItem(
          number: 7,
          title: 'Rule 7: Auto Timer Mode',
          summary: 'Automatic playback by interval or Play-to-End with Random/Loop/Repeat',
          body:
              '1. Interval & Play to End\n'
              '- Adjust interval (3s–120s) or enable "Play to End" so each track finishes before the next starts.\n\n'
              '2. Patterns\n'
              '- Switch between Random, Sequential, and Single Repeat.',
          imageAssets: [
            'assets/images/rule_0701.jpg',
            'assets/images/rule_0702.jpg',
          ],
        ),
        GuideRuleItem(
          number: 8,
          title: 'Rule 8: SHOP & Costumes',
          summary: 'Preview up to 3 times/day and place purchased Costume buttons',
          body:
              '1. Opening SHOP\n'
              '- Open SHOP from the title screen or top bar.\n\n'
              '2. Daily Previews\n'
              '- Each costume can be previewed up to 3 times per day.',
          imageAssets: ['assets/images/rule_0801.jpg'],
        ),
        GuideRuleItem(
          number: 9,
          title: 'Rule 9: DJ Mode',
          summary: 'Hold play, timed overlay play & slide performance',
          body:
              '1. DJ Tabs\n'
              '- Switch to DJ Mode for dedicated DJ tabs.\n\n'
              '2. Hold & Timed Play\n'
              '- Hold buttons play while touched; Timed buttons play for a set duration even when sliding across keys.',
          imageAssets: ['assets/images/rule_0901.jpg'],
        ),
        GuideRuleItem(
          number: 10,
          title: 'Rule 10: Revival Mode',
          summary: 'Play & manage saved 15-second recorded clips',
          body:
              '1. Exhibition\n'
              '- Saved clips appear in Revival tabs.\n\n'
              '2. Playback\n'
              '- Tap a clip to play or stop, and choose Random, Sequential, or Repeat.',
          imageAssets: ['assets/images/rule_1001.jpg'],
        ),
        GuideRuleItem(
          number: 11,
          title: 'Rule 11: Concert Mode',
          summary: 'Limited-time concerts using 3-day tickets & ZIP packs',
          body:
              '1. Tickets\n'
              '- Watch an ad to earn a 3-day ticket (1 ticket consumed per entry).\n\n'
              '2. Limited-Time Data\n'
              '- Concert data is removed once the event ends. Purchased costumes remain.',
          imageAssets: [],
        ),
      ];
    case AppLanguage.zhHans:
      return const [
        GuideRuleItem(
          number: 1,
          title: '第1条：按钮注册与设置',
          summary: '配置音频、换装按钮、播放区间、音量、DJ与随机起点设置',
          body:
              '1. 注册按钮\n'
              '・点击“配置”可选择设备音频或商店已购换装按钮。\n'
              '・换装按钮仅可调整音量；普通按钮可设置名称、区间与音量。\n\n'
              '2. 打开设置\n'
              '・双击按钮下方的名称标签即可打开设置界面。\n\n'
              '3. 区间与模式设置\n'
              '・普通按钮支持起止区间及“多巴胺随机起点”；DJ按钮支持按住播放或定时播放。',
          imageAssets: [
            'assets/images/rule_0101.jpg',
            'assets/images/rule_0102.jpg',
            'assets/images/rule_0103.jpg',
          ],
        ),
        GuideRuleItem(
          number: 2,
          title: '第2条：标签页说明',
          summary: '修改标签名、新增标签、容量上限与列数切换',
          body:
              '1. 修改标签名：双击标签即可重命名。\n'
              '2. 新增标签：点击标签栏右侧“+”通过广告或购买添加。\n'
              '3. 列数显示：点击“列”按钮可在2列、3列、4列间切换。',
          imageAssets: [
            'assets/images/rule_0201.jpg',
            'assets/images/rule_0202.jpg',
            'assets/images/rule_0203.jpg',
          ],
        ),
        GuideRuleItem(
          number: 3,
          title: '第3条：多选删除',
          summary: '批量勾选多个按钮或片段进行删除',
          body:
              '1. 点击“选择删除”进入选择模式。\n'
              '2. 勾选需要删除的项目，再次点击按钮确认即可批量删除。',
          imageAssets: ['assets/images/rule_0301.jpg'],
        ),
        GuideRuleItem(
          number: 4,
          title: '第4条：录音与剪辑',
          summary: '录制60秒时间轴、截取最长15秒并保存至重温模式',
          body:
              '1. 点击“录音”记录操作时间轴，点击“停止”结束录音。\n'
              '2. 在剪辑界面选择最多15秒片段试听并保存到重温标签页。',
          imageAssets: [
            'assets/images/rule_0401.jpg',
            'assets/images/rule_0402.jpg',
          ],
        ),
        GuideRuleItem(
          number: 5,
          title: '第5条：单发切换模式',
          summary: '自动停止当前声音，仅单独播放最新点击的按钮',
          body: '点击按钮会自动停止正在播放的声音，并单独播放新点击的音频。',
          imageAssets: ['assets/images/rule_0501.jpg'],
        ),
        GuideRuleItem(
          number: 6,
          title: '第6条：同时模式(5)',
          summary: '最多同时叠加播放5个声音',
          body: '连续点击按钮最多可同时叠加5个声音，再次点击可单独停止，或点“停止”全部停止。',
          imageAssets: ['assets/images/rule_0601.jpg'],
        ),
        GuideRuleItem(
          number: 7,
          title: '第7条：自动定时器模式',
          summary: '按间隔或播放至结束位置自动切换（随机/循环/单曲重复）',
          body: '可调节3～120秒间隔，或勾选“播放至结束位置”，并切换随机、顺序循环、单曲重复。',
          imageAssets: [
            'assets/images/rule_0701.jpg',
            'assets/images/rule_0702.jpg',
          ],
        ),
        GuideRuleItem(
          number: 8,
          title: '第8条：SHOP与换装',
          summary: '每日最多试听3次并配置已购换装按钮',
          body: '在SHOP中点击猫咪按钮可试听（每项每日限3次），购买后可在“配置”中选用。',
          imageAssets: ['assets/images/rule_0801.jpg'],
        ),
        GuideRuleItem(
          number: 9,
          title: '第9条：DJ模式',
          summary: '按住播放、定时叠加与滑动演奏',
          body: '支持按住发声与触摸定时叠加播放，手指滑动经过按钮也可连续触发。',
          imageAssets: ['assets/images/rule_0901.jpg'],
        ),
        GuideRuleItem(
          number: 10,
          title: '第10条：重温模式',
          summary: '播放与管理保存的15秒录音剪辑',
          body: '展示录制的15秒片段，支持随机、顺序循环与单曲重复连播。',
          imageAssets: ['assets/images/rule_1001.jpg'],
        ),
        GuideRuleItem(
          number: 11,
          title: '第11条：演唱会模式',
          summary: '使用3日有效期门票入场并下载限时演唱会ZIP包',
          body: '观看广告获得3日门票，入场消耗1张。活动结束后数据将清除，已购换装会保留。',
          imageAssets: [],
        ),
      ];
    case AppLanguage.zhHant:
      return const [
        GuideRuleItem(
          number: 1,
          title: '第1條：按鈕註冊與設定',
          summary: '配置音訊、換裝按鈕、播放區間、音量、DJ與隨機起點設定',
          body:
              '1. 註冊按鈕\n'
              '・點擊「配置」可選擇裝置音訊或商店已購換裝按鈕。\n'
              '・換裝按鈕僅可調整音量；一般按鈕可設定名稱、區間與音量。\n\n'
              '2. 開啟設定\n'
              '・雙擊按鈕下方的名稱標籤即可開啟設定畫面。\n\n'
              '3. 區間與模式設定\n'
              '・一般按鈕支援起訖區間及「多巴胺隨機起點」；DJ按鈕支援按住播放或定時播放。',
          imageAssets: [
            'assets/images/rule_0101.jpg',
            'assets/images/rule_0102.jpg',
            'assets/images/rule_0103.jpg',
          ],
        ),
        GuideRuleItem(
          number: 2,
          title: '第2條：分頁說明',
          summary: '修改分頁名稱、新增分頁、容量上限與欄數切換',
          body:
              '1. 修改分頁名稱：雙擊分頁即可重新命名。\n'
              '2. 新增分頁：點擊分頁列右側「+」透過廣告或購買新增。\n'
              '3. 欄數顯示：點擊「欄」按鈕可在2欄、3欄、4欄間切換。',
          imageAssets: [
            'assets/images/rule_0201.jpg',
            'assets/images/rule_0202.jpg',
            'assets/images/rule_0203.jpg',
          ],
        ),
        GuideRuleItem(
          number: 3,
          title: '第3條：多選刪除',
          summary: '批次勾選多個按鈕或片段進行刪除',
          body:
              '1. 點擊「選擇刪除」進入選擇模式。\n'
              '2. 勾選欲刪除的項目，再次點擊按鈕確認即可批次刪除。',
          imageAssets: ['assets/images/rule_0301.jpg'],
        ),
        GuideRuleItem(
          number: 4,
          title: '第4條：錄音與剪輯',
          summary: '錄製60秒時間軸、截取最長15秒並儲存至重溫模式',
          body:
              '1. 點擊「錄音」記錄操作時間軸，點擊「停止」結束錄音。\n'
              '2. 在剪輯畫面選擇最多15秒片段試聽並儲存至重溫分頁。',
          imageAssets: [
            'assets/images/rule_0401.jpg',
            'assets/images/rule_0402.jpg',
          ],
        ),
        GuideRuleItem(
          number: 5,
          title: '第5條：單發切換模式',
          summary: '自動停止目前聲音，僅單獨播放最新點擊的按鈕',
          body: '點擊按鈕會自動停止正在播放的聲音，並單獨播放新點擊的音訊。',
          imageAssets: ['assets/images/rule_0501.jpg'],
        ),
        GuideRuleItem(
          number: 6,
          title: '第6條：同時模式(5)',
          summary: '最多同時疊加播放5個聲音',
          body: '連續點擊按鈕最多可同時疊加5個聲音，再次點擊可單獨停止，或點「停止」全部停止。',
          imageAssets: ['assets/images/rule_0601.jpg'],
        ),
        GuideRuleItem(
          number: 7,
          title: '第7條：自動定時器模式',
          summary: '依間隔或播放至結束位置自動切換（隨機/循環/單曲重複）',
          body: '可調整3～120秒間隔，或勾選「播放至結束位置」，並切換隨機、順序循環、單曲重複。',
          imageAssets: [
            'assets/images/rule_0701.jpg',
            'assets/images/rule_0702.jpg',
          ],
        ),
        GuideRuleItem(
          number: 8,
          title: '第8條：SHOP與換裝',
          summary: '每日最多試聽3次並配置已購換裝按鈕',
          body: '在SHOP中點擊貓咪按鈕可試聽（每項每日限3次），購買後可在「配置」中選用。',
          imageAssets: ['assets/images/rule_0801.jpg'],
        ),
        GuideRuleItem(
          number: 9,
          title: '第9條：DJ模式',
          summary: '按住播放、定時疊加與滑動演奏',
          body: '支援按住發聲與觸控定時疊加播放，手指滑動經過按鈕亦可連續觸發。',
          imageAssets: ['assets/images/rule_0901.jpg'],
        ),
        GuideRuleItem(
          number: 10,
          title: '第10條：重溫模式',
          summary: '播放與管理儲存的15秒錄音剪輯',
          body: '展示錄製的15秒片段，支援隨機、順序循環與單曲重複連播。',
          imageAssets: ['assets/images/rule_1001.jpg'],
        ),
        GuideRuleItem(
          number: 11,
          title: '第11條：演唱會模式',
          summary: '使用3日有效期門票入場並下載限時演唱會ZIP包',
          body: '觀看廣告獲得3日門票，入場消耗1張。活動結束後資料將清除，已購換裝會保留。',
          imageAssets: [],
        ),
      ];
    case AppLanguage.ja:
      return kGuideRules;
  }
}

class GuideImageViewerDialog extends StatefulWidget {
  final GuideRuleItem rule;
  final AppLanguage language;

  const GuideImageViewerDialog({
    super.key,
    required this.rule,
    this.language = AppLanguage.ja,
  });

  @override
  State<GuideImageViewerDialog> createState() => _GuideImageViewerDialogState();
}

class _GuideImageViewerDialogState extends State<GuideImageViewerDialog> {
  int _pageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final images = widget.rule.imageAssets;
    final hasImages = images.isNotEmpty;
    final totalPages = images.length;

    return Dialog(
      backgroundColor: const Color(0xFF141422),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF00F0FF), width: 1.4),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    hasImages
                        ? '${widget.rule.title}（${_pageIndex + 1}/$totalPages）'
                        : widget.rule.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: Colors.white70),
                  tooltip: MuseumController.tr(widget.language, 'close'),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Colors.white12),
          Flexible(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: hasImages
                  ? Image.asset(
                      images[_pageIndex],
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 48),
                        child: Text(
                          MuseumController.tr(widget.language, 'image_preparing'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(vertical: 56),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.image_not_supported_outlined,
                            size: 40,
                            color: Colors.white54,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            MuseumController.tr(widget.language, 'image_preparing'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          if (hasImages) ...[
            const Divider(height: 1, color: Colors.white12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _pageIndex > 0
                        ? () => setState(() => _pageIndex--)
                        : null,
                    icon: const Icon(Icons.chevron_left, size: 18),
                    label: Text(MuseumController.tr(widget.language, 'back')),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFF2A85),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      if (_pageIndex < totalPages - 1) {
                        setState(() => _pageIndex++);
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                    icon: Icon(
                      _pageIndex < totalPages - 1
                          ? Icons.chevron_right
                          : Icons.check,
                      size: 18,
                    ),
                    label: Text(
                      _pageIndex < totalPages - 1
                          ? MuseumController.tr(widget.language, 'next')
                          : MuseumController.tr(widget.language, 'done_close'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class GuideRuleDetailPage extends StatelessWidget {
  final GuideRuleItem rule;
  final VoidCallback? onEnsureSplashBgm;
  final AppLanguage language;

  const GuideRuleDetailPage({
    super.key,
    required this.rule,
    this.onEnsureSplashBgm,
    this.language = AppLanguage.ja,
  });

  @override
  Widget build(BuildContext context) {
    final hasImages = rule.imageAssets.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A10),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12121D),
        title: Text(
          rule.title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF151522),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Text(
                    rule.body,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.65,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              decoration: const BoxDecoration(
                color: Color(0xFF12121D),
                border: Border(top: BorderSide(color: Colors.white12)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!hasImages)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        MuseumController.tr(language, 'image_preparing'),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white60,
                        ),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: hasImages
                            ? const Color(0xFF00F0FF)
                            : const Color(0xFF25253A),
                        foregroundColor:
                            hasImages ? Colors.black : Colors.white70,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        onEnsureSplashBgm?.call();
                        showDialog<void>(
                          context: context,
                          barrierDismissible: false,
                          builder: (_) => PopScope(
                            canPop: false,
                            child: GuideImageViewerDialog(
                              rule: rule,
                              language: language,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(
                        hasImages
                            ? '${MuseumController.tr(language, 'view_images')}（${rule.imageAssets.length}）'
                            : MuseumController.tr(language, 'image_preparing'),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GuideRuleListPage extends StatelessWidget {
  final VoidCallback? onEnsureSplashBgm;
  final AppLanguage language;

  const GuideRuleListPage({
    super.key,
    this.onEnsureSplashBgm,
    this.language = AppLanguage.ja,
  });

  @override
  Widget build(BuildContext context) {
    final rules = localizedGuideRules(language);
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A10),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12121D),
        title: const Text(
          'GUIDEBOOK',
          style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          itemCount: rules.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final rule = rules[index];
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                onEnsureSplashBgm?.call();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => GuideRuleDetailPage(
                      rule: rule,
                      onEnsureSplashBgm: onEnsureSplashBgm,
                      language: language,
                    ),
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF151522),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF00F0FF).withOpacity(0.55),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rule.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            rule.summary,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.chevron_right,
                      color: Color(0xFF00F0FF),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BackgroundAudioService.instance.init();
  runApp(const DopagakiMuseumApp());
}

class DopagakiMuseumApp extends StatefulWidget {
  const DopagakiMuseumApp({super.key});

  @override
  State<DopagakiMuseumApp> createState() => _DopagakiMuseumAppState();
}

class _DopagakiMuseumAppState extends State<DopagakiMuseumApp> {
  final MuseumController _sharedController = MuseumController();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    unawaited(_initApp());
  }

  Future<void> _initApp() async {
    await _sharedController.init();
    if (mounted) {
      setState(() => _initialized = true);
    }
  }

  @override
  void dispose() {
    _sharedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ドパガキミュージアム',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A10),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF2A85),
          secondary: Color(0xFF00F0FF),
        ),
      ),
      home: StartupSplashPage(
        controller: _sharedController,
        initialized: _initialized,
      ),
    );
  }
}

class StartupSplashPage extends StatefulWidget {
  final MuseumController controller;
  final bool initialized;

  const StartupSplashPage({
    super.key,
    required this.controller,
    required this.initialized,
  });

  @override
  State<StartupSplashPage> createState() => _StartupSplashPageState();
}

class _StartupPrecautionsPageViewerDialog extends StatefulWidget {
  final AppLanguage language;

  const _StartupPrecautionsPageViewerDialog({
    this.language = AppLanguage.ja,
  });

  @override
  State<_StartupPrecautionsPageViewerDialog> createState() =>
      _StartupPrecautionsPageViewerDialogState();
}

class _StartupPrecautionsPageViewerDialogState
    extends State<_StartupPrecautionsPageViewerDialog> {
  static const List<String> _imagePaths = [
    'assets/images/precautions_guide01.jpg',
    'assets/images/precautions_guide02.jpg',
  ];

  static const List<String> _fallbackPaths = [
    'assets/images/precautions_guide01.png',
    'assets/images/precautions_guide02.png',
  ];

  int _pageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final totalPages = _imagePaths.length;

    return Dialog(
      backgroundColor: const Color(0xFF141422),
      insetPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFFFD54F), width: 1.6),
      ),
      child: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFFFD54F),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${MuseumController.tr(widget.language, 'precautions_header')}（${_pageIndex + 1}/$totalPages）',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Colors.white12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: SizedBox.expand(
                  child: Image.asset(
                    _imagePaths[_pageIndex],
                    fit: BoxFit.fill,
                    gaplessPlayback: true,
                    errorBuilder: (_, __, ___) => Image.asset(
                      _fallbackPaths[_pageIndex],
                      fit: BoxFit.fill,
                      gaplessPlayback: true,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Text(
                          '注意事項画像を読み込めませんでした',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          const Divider(height: 1, color: Colors.white12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _pageIndex > 0
                      ? () => setState(() => _pageIndex--)
                      : null,
                  icon: const Icon(Icons.chevron_left, size: 18),
                  label: Text(MuseumController.tr(widget.language, 'back')),
                ),
                const Spacer(),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _pageIndex < totalPages - 1
                        ? const Color(0xFF00F0FF)
                        : const Color(0xFFFFD54F),
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () {
                    if (_pageIndex < totalPages - 1) {
                      setState(() => _pageIndex++);
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
                  icon: Icon(
                    _pageIndex < totalPages - 1
                        ? Icons.chevron_right
                        : Icons.check,
                    size: 18,
                  ),
                  label: Text(
                    _pageIndex < totalPages - 1
                        ? MuseumController.tr(widget.language, 'next')
                        : MuseumController.tr(widget.language, 'confirm'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          ],
        ),
      ),
    );
  }
}

class _PrecautionsTextAndImageDialog extends StatelessWidget {
  final VoidCallback? onEnsureSplashBgm;
  final AppLanguage language;

  const _PrecautionsTextAndImageDialog({
    this.onEnsureSplashBgm,
    this.language = AppLanguage.ja,
  });

  Widget _buildSection({
    required String title,
    required String body,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFF1D1D2E),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00F0FF),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            body,
            style: const TextStyle(
              fontSize: 12.5,
              height: 1.55,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String titleText;
    final String adRecTitle;
    final String adRecBody;
    final List<({String t, String b})> sections;

    switch (language) {
      case AppLanguage.en:
        titleText = 'Must-Read: Billing & Usage Precautions';
        adRecTitle = 'We recommend playing with ads first';
        adRecBody =
            'You can expand button slots and add new tabs by watching ads without spending money.\nPlease try the controls and features using ads first.';
        sections = const [
          (
            t: '1. Accidental Purchase Refunds (Within 48 Hours)',
            b: 'Under Google Play policies, you can request a refund within 48 hours of an accidental purchase via your Google Play order history.\nAfter 48 hours, automatic refunds may not be available.',
          ),
          (
            t: '2. Tab Purchases Are Per-Mode & Per-Tab',
            b: 'Tabs are completely separate across Standard Modes (Single/Multi/Timer), DJ Mode, and Revival Mode.\nSlots and purchases do not carry over between modes or tabs.',
          ),
          (
            t: '3. No Account Registration Required',
            b: 'No separate app login is required. Purchases are managed safely through your Google Play account.',
          ),
          (
            t: '4. Reinstalls & Local Data',
            b: 'Store purchase history can be restored with the same Google account.\n*Local data such as recorded clips and button layouts are not restored automatically upon reinstall or device change.',
          ),
          (
            t: '5. Caution: High Volume Playback',
            b: 'Depending on device volume and audio files, loud audio may play suddenly. Lower your volume before using earphones.',
          ),
        ];
        break;
      case AppLanguage.zhHans:
        titleText = '必读：付费与使用重要注意事项';
        adRecTitle = '建议先通过观看广告免费体验';
        adRecBody =
            '本应用无需付费，通过观看广告即可增加按钮栏位和新建标签页。\n建议先使用广告功能体验操作与玩法。';
        sections = const [
          (
            t: '1. 误触退款（48小时内）',
            b: '根据 Google Play 规定，误操作购买可在购买后48小时内于 Google Play 订单历史中自行申请退款。\n超过48小时可能无法自动退款。',
          ),
          (
            t: '2. 标签购买按模式与标签独立计算',
            b: '普通模式（单发/同时/定时器）、DJ模式与重温模式的标签完全独立，栏位与购买记录不跨模式继承。',
          ),
          (
            t: '3. 无需注册账号',
            b: '无需单独注册应用账号，所有购买均通过 Google Play 账号安全管理。',
          ),
          (
            t: '4. 重装与本地数据说明',
            b: '使用同一 Google 账号可恢复商店购买记录。\n※但保存在本机的录音剪辑与按钮配置等本地数据在卸载重装或换机时不会自动恢复。',
          ),
          (
            t: '5. 注意大音量播放',
            b: '受设备音量与音频文件电平影响，可能会突然播放较大音量，使用耳机前请先调低音量。',
          ),
        ];
        break;
      case AppLanguage.zhHant:
        titleText = '必讀：付費與使用重要注意事項';
        adRecTitle = '建議先透過觀看廣告免費體驗';
        adRecBody =
            '本應用程式無需付費，透過觀看廣告即可增加按鈕欄位與新增分頁。\n建議先使用廣告功能體驗操作與玩法。';
        sections = const [
          (
            t: '1. 誤觸退款（48小時內）',
            b: '依據 Google Play 規定，誤操作購買可在購買後48小時內於 Google Play 訂單記錄中自行申請退款。\n超過48小時可能無法自動退款。',
          ),
          (
            t: '2. 分頁購買依模式與分頁獨立計算',
            b: '一般模式（單發/同時/定時器）、DJ模式與重溫模式的分頁完全獨立，欄位與購買記錄不跨模式繼承。',
          ),
          (
            t: '3. 無需註冊帳號',
            b: '無需單獨註冊應用程式帳號，所有購買均透過 Google Play 帳號安全管理。',
          ),
          (
            t: '4. 重裝與本機資料說明',
            b: '使用同一 Google 帳號可恢復商店購買記錄。\n※但儲存在本機的錄音剪輯與按鈕配置等本機資料在解除安裝或換機時不會自動恢復。',
          ),
          (
            t: '5. 注意大音量播放',
            b: '受裝置音量與音訊檔案電平影響，可能會突然播放較大音量，使用耳機前請先調低音量。',
          ),
        ];
        break;
      case AppLanguage.ja:
        titleText = '必読：お金とご利用に関する大切な注意事項';
        adRecTitle = 'まずは広告のみで遊ぶことをお勧めします';
        adRecBody =
            '本アプリは課金をしなくても、広告視聴によってボタン枠の追加や新しいタブの追加を行い、十分に遊ぶことができます。\nまずは広告機能で操作感や楽しみ方をお試しください。';
        sections = const [
          (
            t: '1. 誤タップ返金（48時間以内）について',
            b: 'Google Play の規定により、誤操作や意図しない購入の場合、購入から48時間以内であれば Google Play ストアの注文履歴・ヘルプからユーザー様ご自身で返金リクエストが可能です。\n48時間を超えると自動返金の対象外となる場合があります。購入前の確認画面を必ずご確認ください。',
          ),
          (
            t: '2. タブ購入はモード・タブごとに個別です',
            b: '本アプリは「通常系モード（単発・同時・タイマー）」「DJモード」「リバイバルモード」でタブが完全に分かれています。\n・別モード・別タブへの枠や購入の引き継ぎはありません。\n・枠拡張やタブ追加は各モード・タブごとに個別購入（または広告視聴）が必要となります。',
          ),
          (
            t: '3. アカウント登録不要（Googleアカウント前提）',
            b: 'アプリ独自の会員登録やログインは一切不要です。\nGoogle Play アカウントを通じて安全に課金や購入管理が行われますので、アプリ起動後すぐにご利用いただけます。',
          ),
          (
            t: '4. 再DL・機種変時の購入履歴とローカルデータ',
            b: 'ストアでの購入履歴は同じ Google アカウントで復元可能です。\n※ただし端末内に保存された録音クリップやボタン配置などのローカルデータは、アプリの再インストールや機種変更時に自動復元されません。',
          ),
          (
            t: '5. 大音量再生にご注意',
            b: '端末のメディア音量設定や登録した音源ファイルの音量レベルにより、突然大音量で音声が流れる可能性があります。\nイヤホン使用時や周囲の環境に合わせ、事前に端末の音量を下げてご確認ください。',
          ),
        ];
        break;
    }

    return AlertDialog(
      backgroundColor: const Color(0xFF141422),
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFFFD54F), width: 1.5),
      ),
      title: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Color(0xFFFFD54F),
            size: 22,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              titleText,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFF2A85).withOpacity(0.18),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFFF2A85),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.recommend,
                        color: Color(0xFFFF2A85),
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          adRecTitle,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFF80B5),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    adRecBody,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.55,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            for (final sec in sections) ...[
              const SizedBox(height: 10),
              _buildSection(title: sec.t, body: sec.b),
            ],
          ],
        ),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF00F0FF),
            side: const BorderSide(color: Color(0xFF00F0FF)),
          ),
          onPressed: () {
            onEnsureSplashBgm?.call();
            showDialog<void>(
              context: context,
              barrierDismissible: false,
              builder: (_) => PopScope(
                canPop: false,
                child: _StartupPrecautionsPageViewerDialog(language: language),
              ),
            );
          },
          icon: const Icon(Icons.photo_library_outlined, size: 17),
          label: Text(
            MuseumController.tr(language, 'view_images_2'),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFFFD54F),
            foregroundColor: Colors.black,
          ),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            MuseumController.tr(language, 'confirm'),
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

class _StartupSplashPageState extends State<StartupSplashPage>
    with WidgetsBindingObserver {
  static const double _startupBgmVolume = 0.25;

  final AudioPlayer _bgmPlayer = AudioPlayer();
  bool _scheduledFirstLaunchCheck = false;
  int _bgmToken = 0;

  bool _navigated = false;
  bool _shopOpen = false;
  bool _guideOpen = false;
  bool _precautionsOpen = false;

  bool get _canPlaySplashBgm =>
      !_shopOpen && !_navigated && !_precautionsOpen && mounted;

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.controller.addListener(_onControllerChanged);
    unawaited(_startSplashBgm());
    _scheduleFirstLaunchPrecautionsIfNeeded();
  }

  @override
  void didUpdateWidget(covariant StartupSplashPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.initialized && widget.initialized) {
      _scheduleFirstLaunchPrecautionsIfNeeded();
    }
  }

  void _scheduleFirstLaunchPrecautionsIfNeeded() {
    if (_scheduledFirstLaunchCheck || !widget.initialized || _navigated) {
      return;
    }
    if (!widget.controller.hasShownFirstLaunchPrecautions) {
      _scheduledFirstLaunchCheck = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_navigated) {
          unawaited(_showStartupPrecautionsModal());
        }
      });
    }
  }

  Future<void> _showStartupPrecautionsModal() async {
    if (_precautionsOpen || _navigated || !mounted) return;
    _precautionsOpen = true;
    await _stopSplashBgm();
    if (!mounted) {
      _precautionsOpen = false;
      return;
    }
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: _StartupPrecautionsPageViewerDialog(
          language: widget.controller.appLanguage,
        ),
      ),
    );
    await widget.controller.markFirstLaunchPrecautionsShown();
    _precautionsOpen = false;
    if (_canPlaySplashBgm) {
      await _startSplashBgm();
    }
  }

  Future<void> _onMustReadTap() async {
    if (_precautionsOpen || _guideOpen || _shopOpen || _navigated) return;
    _precautionsOpen = true;
    await _startSplashBgm();
    if (!mounted) {
      _precautionsOpen = false;
      return;
    }
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: _PrecautionsTextAndImageDialog(
          language: widget.controller.appLanguage,
          onEnsureSplashBgm: () => unawaited(_startSplashBgm()),
        ),
      ),
    );
    _precautionsOpen = false;
    if (_canPlaySplashBgm) {
      await _startSplashBgm();
    }
  }

  Future<void> _startSplashBgm() async {
    if (!_canPlaySplashBgm) {
      await _stopSplashBgm();
      return;
    }
    final int token = ++_bgmToken;
    try {
      if (_bgmPlayer.audioSource == null) {
        await _bgmPlayer.setAsset('assets/audio/app_main_song.mp3');
      }
      if (token != _bgmToken || !_canPlaySplashBgm) {
        await _bgmPlayer.stop();
        return;
      }
      await _bgmPlayer.setLoopMode(LoopMode.one);
      await _bgmPlayer.setVolume(_startupBgmVolume);
      if (token != _bgmToken || !_canPlaySplashBgm) {
        await _bgmPlayer.stop();
        return;
      }
      if (!_bgmPlayer.playing) {
        await _bgmPlayer.play();
      }
      if (token != _bgmToken || !_canPlaySplashBgm) {
        await _bgmPlayer.stop();
      }
    } catch (_) {}
  }

  Future<void> _stopSplashBgm() async {
    _bgmToken++;
    try {
      await _bgmPlayer.stop();
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_canPlaySplashBgm) {
        unawaited(_startSplashBgm());
      }
    } else {
      // 起動画面ではバックグラウンド維持せず停止（バックグラウンドボタン押下時のみ維持）
      unawaited(_stopSplashBgm());
    }
  }

  Future<void> _onLetsPlayTap() async {
    if (_navigated || _precautionsOpen) return;
    _navigated = true;
    await _stopSplashBgm();
    if (!widget.initialized) {
      await widget.controller.init();
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => MuseumHomePage(controller: widget.controller),
      ),
    );
  }

  Future<void> _onHowToPlayTap() async {
    if (_guideOpen || _shopOpen || _navigated || _precautionsOpen) return;
    _guideOpen = true;
    await _startSplashBgm();
    if (!mounted) {
      _guideOpen = false;
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GuideRuleListPage(
          language: widget.controller.appLanguage,
          onEnsureSplashBgm: () => unawaited(_startSplashBgm()),
        ),
      ),
    );
    _guideOpen = false;
    if (_canPlaySplashBgm) {
      await _startSplashBgm();
    }
  }

  @override
  void dispose() {
    _navigated = true;
    _bgmToken++;
    WidgetsBinding.instance.removeObserver(this);
    widget.controller.removeListener(_onControllerChanged);
    unawaited(_bgmPlayer.stop());
    unawaited(_bgmPlayer.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.controller.appLanguage;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0A10),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth > 0 ? constraints.maxWidth : 360.0;
              final h = constraints.maxHeight > 0 ? constraints.maxHeight : 640.0;
              // 縦幅も画面いっぱいに広げる
              final gifHeight = h;
              return SizedBox(
                width: w,
                height: h,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            'assets/images/bg_kidou_up.gif',
                            width: w,
                            height: gifHeight,
                            fit: BoxFit.fill,
                            gaplessPlayback: true,
                            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                          ),
                          Align(
                            alignment: const Alignment(0, 0.34),
                            child: SizedBox(
                              width: w * 0.72,
                              height: gifHeight * 0.13,
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onTap: _onLetsPlayTap,
                              ),
                            ),
                          ),
                          Align(
                            alignment: const Alignment(0, 0.56),
                            child: SizedBox(
                              width: w * 0.72,
                              height: gifHeight * 0.13,
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onTap: () async {
                                  if (_shopOpen || _navigated || _precautionsOpen) return;
                                  _shopOpen = true;
                                  await _stopSplashBgm();
                                  if (!widget.initialized) {
                                    await widget.controller.init();
                                  }
                                  if (!mounted) return;
                                  await showCostumeShopDialog(
                                    context: context,
                                    controller: widget.controller,
                                    silenceOtherAudio: () async {
                                      await _stopSplashBgm();
                                    },
                                  );
                                  _shopOpen = false;
                                  if (_canPlaySplashBgm) {
                                    await _startSplashBgm();
                                  }
                                },
                              ),
                            ),
                          ),
                          Align(
                            alignment: const Alignment(0, 0.78),
                            child: SizedBox(
                              width: w * 0.72,
                              height: gifHeight * 0.13,
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onTap: _onHowToPlayTap,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // 左下：言語切り替えボタン（日本語 → 英語 → 中文、中文のとき右側に簡体字/繁体字を表示）
                    Positioned(
                      left: 10,
                      bottom: 12,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Material(
                            color: const Color(0xFF141422).withOpacity(0.94),
                            borderRadius: BorderRadius.circular(20),
                            elevation: 6,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => unawaited(
                                widget.controller.cycleLanguagePrimary(),
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFF00F0FF),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.language,
                                      size: 15,
                                      color: Color(0xFF00F0FF),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      widget.controller.primaryLanguageButtonLabel,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF00F0FF),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (widget.controller.isChineseSelected) ...[
                            const SizedBox(width: 5),
                            _buildChineseVariantChip(
                              label: '簡体字',
                              selected: lang == AppLanguage.zhHans,
                              onTap: () => unawaited(
                                widget.controller.setAppLanguage(AppLanguage.zhHans),
                              ),
                            ),
                            const SizedBox(width: 4),
                            _buildChineseVariantChip(
                              label: '繁体字',
                              selected: lang == AppLanguage.zhHant,
                              onTap: () => unawaited(
                                widget.controller.setAppLanguage(AppLanguage.zhHant),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Positioned(
                      right: 10,
                      bottom: 12,
                      child: Material(
                        color: const Color(0xFF141422).withOpacity(0.94),
                        borderRadius: BorderRadius.circular(20),
                        elevation: 6,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: _onMustReadTap,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFFFD54F),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.warning_amber_rounded,
                                  size: 15,
                                  color: Color(0xFFFFD54F),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  MuseumController.tr(lang, 'must_read_btn'),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFFFD54F),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildChineseVariantChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected
          ? const Color(0xFF00F0FF)
          : const Color(0xFF141422).withOpacity(0.94),
      borderRadius: BorderRadius.circular(16),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF00F0FF),
              width: 1.2,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              color: selected ? Colors.black : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
