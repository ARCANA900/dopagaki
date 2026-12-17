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
        '1. 録音の開始・最大60秒録音・自動停止\n'
        '・「録音」を押すと再生中の音が止まり、録音状態に切り替わります（鳴らしたボタンや再生区間がタイムログとして記録されます）。\n'
        '・録音は最大60秒で自動停止します。\n'
        '・「停止」を押すと録音が終了します。\n\n'
        '2. 切り抜き画面での範囲調整と試聴\n'
        '・停止後に開く切り抜き画面で、記録された時間軸から切り抜き区間（開始〜終了）を指定できます。\n'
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
        '・他のモードで録音・切り抜き保存した録音から作成したクリップがここに展示されます。\n\n'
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
              '- Select a segment from the recorded timeline and preview it.\n\n'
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
          summary: 'Play & manage saved recorded clips',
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
          summary: '最长录制60秒并保存所选片段至重温模式',
          body:
              '1. 点击“录音”记录操作时间轴，点击“停止”结束录音。\n'
              '2. 在剪辑界面选择录音片段试听并保存到重温标签页。',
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
          summary: '播放与管理保存的录音剪辑',
          body: '展示录制的片段，支持随机、顺序循环与单曲重复连播。',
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
          summary: '最長錄製60秒並儲存所選片段至重溫模式',
          body:
              '1. 點擊「錄音」記錄操作時間軸，點擊「停止」結束錄音。\n'
              '2. 在剪輯畫面選擇錄音片段試聽並儲存至重溫分頁。',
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
          summary: '播放與管理儲存的錄音剪輯',
          body: '展示錄製的片段，支援隨機、順序循環與單曲重複連播。',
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

  bool _navigated = false;
  bool _shopOpen = false;
  bool _guideOpen = false;
  bool _precautionsOpen = false;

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
    if (!_navigated && !_shopOpen && mounted) {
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
    if (!_navigated && !_shopOpen && mounted) {
      await _startSplashBgm();
    }
  }

  Future<void> _startSplashBgm() async {
    if (_shopOpen || _navigated) return;
    try {
      if (_bgmPlayer.audioSource == null) {
        await _bgmPlayer.setAsset('assets/audio/app_main_song.mp3');
      }
      await _bgmPlayer.setLoopMode(LoopMode.one);
      await _bgmPlayer.setVolume(_startupBgmVolume);
      if (!_shopOpen && !_navigated && mounted) {
        if (!_bgmPlayer.playing) {
          await _bgmPlayer.play();
        }
      }
    } catch (_) {}
  }

  Future<void> _stopSplashBgm() async {
    try {
      await _bgmPlayer.stop();
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (!_navigated && !_shopOpen && mounted) {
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
    if (!_navigated && !_shopOpen && mounted) {
      await _startSplashBgm();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.controller.removeListener(_onControllerChanged);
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
                            errorBuilder: (_, __, ___) => Image.asset(
                              'assets/images/bg_main.png',
                              width: w,
                              height: gifHeight,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const ColoredBox(
                                color: Color(0xFF0A0A10),
                              ),
                            ),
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
                                  if (!_navigated && mounted) {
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

Future<void> showCostumeShopDialog({
  required BuildContext context,
  required MuseumController controller,
  Future<void> Function()? silenceOtherAudio,
}) async {
  await controller.stopAllPlayback();
  await controller.stopPreviewPlayback();
  if (silenceOtherAudio != null) {
    await silenceOtherAudio();
  }
  if (!context.mounted) return;

  String selectedAnimal = 'cat';
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => PopScope(
      canPop: false,
      child: StatefulBuilder(
        builder: (sCtx, setLocal) {
          final animalTabs = controller.shopAnimalTabs;
          final voiceItems = controller.shopItemsForAnimal(
            selectedAnimal,
            category: CostumeCategory.voice,
          );
          final songItems = controller.shopItemsForAnimal(
            selectedAnimal,
            category: CostumeCategory.song,
          );

          Widget buildShopCard(CostumeItemModel item) {
            final owned = controller.isCostumeOwned(item.id);
            final remainPreview = controller.remainingPreviewCount(item.id);
            final isPlayingThis = controller.previewingItemId == item.id;
            final activeAsset = item.category == CostumeCategory.song
                ? 'assets/images/button_red_active_cat2.gif'
                : 'assets/images/button_red_active_cat.gif';
            final canPreview = remainPreview > 0;

            return Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF1D1D2E),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isPlayingThis
                      ? const Color(0xFFFF2A85)
                      : (owned ? const Color(0xFF00F0FF) : Colors.white24),
                  width: isPlayingThis ? 1.8 : 1.0,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: canPreview
                        ? () async {
                            if (silenceOtherAudio != null) {
                              await silenceOtherAudio();
                            }
                            await controller.onShopCatButtonPressed(item);
                            setLocal(() {});
                          }
                        : null,
                    child: Opacity(
                      opacity: canPreview ? 1.0 : 0.55,
                      child: SizedBox(
                        height: 58,
                        child: Image.asset(
                          isPlayingThis
                              ? activeAsset
                              : 'assets/images/button_red_normal_cat.png',
                          fit: BoxFit.contain,
                          gaplessPlayback: true,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.pets,
                            color: Color(0xFFFF2A85),
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '残$remainPreview/3回',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: remainPreview > 0
                          ? const Color(0xFF00F0FF)
                          : Colors.white38,
                    ),
                  ),
                  const SizedBox(height: 5),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: owned
                            ? Colors.white24
                            : const Color(0xFFFF2A85),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        minimumSize: const Size(0, 26),
                      ),
                      onPressed: owned
                          ? null
                          : () async {
                              final confirmed = await showDialog<bool>(
                                context: sCtx,
                                barrierDismissible: false,
                                builder: (confirmCtx) => PopScope(
                                  canPop: false,
                                  child: AlertDialog(
                                    backgroundColor: const Color(0xFF1B1B2B),
                                    title: const Text('購入確認'),
                                    content: Text(
                                      '${item.title}\n¥${item.priceYen}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        height: 1.6,
                                      ),
                                    ),
                                    actionsAlignment: MainAxisAlignment.center,
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(confirmCtx, false),
                                        child: const Text('キャンセル'),
                                      ),
                                      FilledButton(
                                        style: FilledButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFFF2A85),
                                        ),
                                        onPressed: () =>
                                            Navigator.pop(confirmCtx, true),
                                        child: const Text('購入する'),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                              if (confirmed == true) {
                                await controller.purchaseCostumeItem(item.id);
                                if (sCtx.mounted) {
                                  setLocal(() {});
                                }
                              }
                            },
                      child: Text(
                        owned ? '所持済' : '￥0',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          Widget buildThreeColumnSection(
            String sectionTitle,
            List<CostumeItemModel> list,
          ) {
            final rows = <Widget>[];
            for (int i = 0; i < list.length; i += 3) {
              final chunk = [
                list[i],
                if (i + 1 < list.length) list[i + 1],
                if (i + 2 < list.length) list[i + 2],
              ];
              rows.add(
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (int c = 0; c < 3; c++) ...[
                        if (c > 0) const SizedBox(width: 6),
                        Expanded(
                          child: c < chunk.length
                              ? buildShopCard(chunk[c])
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sectionTitle,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00F0FF),
                  ),
                ),
                const SizedBox(height: 6),
                ...rows,
              ],
            );
          }

          return AlertDialog(
            backgroundColor: const Color(0xFF151522),
            title: const Text('着せ替え SHOP（猫ボタンタップで試聴）'),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: animalTabs.map((tabInfo) {
                        final isSel = tabInfo.animalId == selectedAnimal;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(tabInfo.label),
                            selected: isSel,
                            onSelected: (_) {
                              setLocal(() => selectedAnimal = tabInfo.animalId);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buildThreeColumnSection('VOICE（${voiceItems.length}件・起動GIF: active_cat）', voiceItems),
                          const SizedBox(height: 8),
                          buildThreeColumnSection('SONG（${songItems.length}件・起動GIF: active_cat2）', songItems),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              FilledButton(
                onPressed: () async {
                  await controller.stopPreviewPlayback();
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('閉じる'),
              ),
            ],
          );
        },
      ),
    ),
  );
  await controller.stopPreviewPlayback();
}

class MuseumHomePage extends StatefulWidget {
  final MuseumController? controller;

  const MuseumHomePage({super.key, this.controller});

  @override
  State<MuseumHomePage> createState() => _MuseumHomePageState();
}

class _MuseumHomePageState extends State<MuseumHomePage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final MuseumController controller;
  late final bool _ownsController;
  late final AnimationController _shakeController;
  late final AnimationController _glitchController;
  int _lastSeenGlitchNonce = 0;
  bool _autoClipModalScheduled = false;
  bool _isClippingModalOpen = false;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    controller = widget.controller ?? MuseumController();
    WidgetsBinding.instance.addObserver(this);
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _glitchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    controller.addListener(_onControllerUpdated);
    if (_ownsController) {
      controller.init();
    } else if (mounted) {
      setState(() {});
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      controller.onAppResumedFromBackground();
      if (mounted) setState(() {});
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      // コンサートモード中は停止。それ以外は「バックグラウンドボタン」押下時のみ継続
      if (controller.currentMode == PlayMode.concert) {
        controller.stopAllPlayback();
        controller.stopPreviewPlayback();
      } else if (!controller.isExplicitBackgroundRequested) {
        controller.stopAllPlayback();
        controller.stopPreviewPlayback();
      }
    }
  }

  void _onControllerUpdated() {
    if (controller.glitchNonce != _lastSeenGlitchNonce) {
      _lastSeenGlitchNonce = controller.glitchNonce;
      _shakeController.forward(from: 0);
      _glitchController.forward(from: 0);
    }
    if (controller.recordingAutoStopped && !_autoClipModalScheduled) {
      _autoClipModalScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_showRevivalClippingModal());
      });
    } else if (!controller.recordingAutoStopped) {
      _autoClipModalScheduled = false;
    }
    if (mounted) setState(() {});
  }

  void _applySystemUi(bool fullScreen) {
    SystemChrome.setEnabledSystemUIMode(
      fullScreen ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
  }

  void _showBriefToast(String message, {int seconds = 2}) {
    if (!mounted) return;
    showCenterFrontNotice(context, message, seconds: seconds);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    controller.removeListener(_onControllerUpdated);
    if (_ownsController) {
      controller.dispose();
    }
    _shakeController.dispose();
    _glitchController.dispose();
    super.dispose();
  }

  String _modeLabel(PlayMode mode) {
    switch (mode) {
      case PlayMode.single:
        return '単発切替';
      case PlayMode.multi:
        return '同時(5)';
      case PlayMode.autoTimer:
        return '自動タイマー';
      case PlayMode.dj:
        return 'DJモード';
      case PlayMode.revival:
        return 'リバイバル';
      case PlayMode.concert:
        return 'コンサート';
    }
  }

  String _modeDescription(PlayMode mode) {
    final lang = controller.appLanguage;
    if (lang != AppLanguage.ja) {
      switch (mode) {
        case PlayMode.single:
          return lang == AppLanguage.en
              ? 'Single Mode: Stops any currently playing audio and plays only the newly tapped button.'
              : '单发切换模式：自动停止正在播放的声音，仅单独播放最新点击的按钮。';
        case PlayMode.multi:
          return lang == AppLanguage.en
              ? 'Multi Mode (5): Layers up to 5 sounds simultaneously.'
              : '同时模式(5)：最多可同时叠加播放5个声音。';
        case PlayMode.autoTimer:
          return lang == AppLanguage.en
              ? 'Auto Timer Mode: Automatically plays buttons by interval (3s–120s) or Play-to-End with Random, Sequential, or Single Repeat.'
              : '自动定时器模式：按设定间隔（3秒～120秒）或播放至结束位置自动切换播放。';
        case PlayMode.dj:
          return lang == AppLanguage.en
              ? 'DJ Mode: Supports Hold playback while touched and Timed overlay playback when tapped or slid across.'
              : 'DJ模式：支持按住发声与触摸后定时叠加播放，适合滑动演奏。';
        case PlayMode.revival:
          return lang == AppLanguage.en
              ? 'Revival Mode: Plays and exhibits clips trimmed from your recordings.'
              : '重温模式：展示与播放从录音中截取的精彩片段。';
        case PlayMode.concert:
          return lang == AppLanguage.en
              ? 'Concert Mode: Limited-time stage & audio packs unlocked with 3-day tickets and ZIP downloads.'
              : '演唱会模式：使用3日有效期门票与ZIP下载体验限时演唱会舞台与歌曲。';
      }
    }
    switch (mode) {
      case PlayMode.single:
        return 'ボタンをタップすると、現在再生中の音を自動で停止し、新しくタップした音だけを単独で再生します。';
      case PlayMode.multi:
        return '最大5つまでの音声を同時に重ねて再生できます。複数のSEやボイスを組み合わせて鳴らしたい時に最適です。';
      case PlayMode.autoTimer:
        return '設定した間隔（3秒〜120秒）ごとに自動再生を行います。右のボタンで「ランダム」「巡回」「1曲リピート」を切り替えられます（長押しで説明）。';
      case PlayMode.dj:
        return '押している間だけ鳴るホールド再生と、タッチ後に指定時間ぶん独立して重ね再生できるDJボタンで演奏できるモードです。';
      case PlayMode.revival:
        return 'アプリ内で録音（再生履歴・区間記録）して切り抜いた音声を展示・再生する特別モードです。';
      case PlayMode.concert:
        return '期間限定のコンサートモードです。チケット（3日期限・広告で1枚入手／入場で1枚消費）とZIPダウンロードで各コンサートのステージや楽曲を楽しめます。';
    }
  }

  Future<void> _showControlDescriptionDialog({
    required String title,
    required String description,
  }) async {
    HapticFeedback.mediumImpact();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151522),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFF00F0FF), width: 1.2),
        ),
        title: Row(
          children: [
            const Icon(Icons.help_outline, color: Color(0xFF00F0FF), size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          description,
          style: const TextStyle(fontSize: 13.5, height: 1.6, color: Colors.white70),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF00F0FF),
              foregroundColor: Colors.black,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  String _autoTimerPatternLabel(AutoTimerPattern pattern) {
    switch (pattern) {
      case AutoTimerPattern.random:
        return 'ランダム';
      case AutoTimerPattern.sequential:
        return '巡回';
      case AutoTimerPattern.singleRepeat:
        return '1曲リピート';
    }
  }

  IconData _autoTimerPatternIcon(AutoTimerPattern pattern) {
    switch (pattern) {
      case AutoTimerPattern.random:
        return Icons.shuffle;
      case AutoTimerPattern.sequential:
        return Icons.repeat;
      case AutoTimerPattern.singleRepeat:
        return Icons.repeat_one;
    }
  }

  String _autoTimerPatternDescription(AutoTimerPattern pattern) {
    switch (pattern) {
      case AutoTimerPattern.random:
        return 'ランダム：現在のタブ内のボタンからランダムで自動再生します。2度続けて同じボタンにならないように選びます。';
      case AutoTimerPattern.sequential:
        return '巡回：現在のタブ内のボタンを順番に再生し、最後までいったら先頭へ戻ります。';
      case AutoTimerPattern.singleRepeat:
        return '1曲リピート：直前に押した（または選んだ）1つのボタンを繰り返し自動再生します。';
    }
  }

  String _modeAssetPath(PlayMode mode) {
    switch (mode) {
      case PlayMode.single:
        return 'assets/images/mode_single.png';
      case PlayMode.multi:
        return 'assets/images/mode_multi.png';
      case PlayMode.autoTimer:
        return 'assets/images/mode_auto_timer.png';
      case PlayMode.dj:
        return 'assets/images/mode_dj.png';
      case PlayMode.revival:
        return 'assets/images/mode_revival.png';
      case PlayMode.concert:
        return 'assets/images/mode_concert.png';
    }
  }

  Future<bool> _handleSelectionDeleteOnScreenSwitch() async {
    if (!controller.isSelectionDeleteMode) return true;
    final count = controller.selectedDeleteCount;
    if (count == 0) {
      final abort = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: const Color(0xFF151522),
            title: const Text('選択削除の確認'),
            content: const Text('選択削除を中止しますか？'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('いいえ'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('はい'),
              ),
            ],
          ),
        ),
      );
      if (abort == true) {
        controller.cancelSelectionDeleteMode();
        return true;
      }
      return false;
    } else {
      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: const Color(0xFF151522),
            title: const Text('選択削除の確認'),
            content: Text('選択した $count 件を削除しますか？'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('いいえ'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('はい'),
              ),
            ],
          ),
        ),
      );
      if (confirmed == true) {
        await controller.executeSelectionDelete();
        _showBriefToast('$count件削除しました', seconds: 2);
        return true;
      }
      return false;
    }
  }

  Future<void> _returnToTitleScreen() async {
    if (!await _handleSelectionDeleteOnScreenSwitch()) {
      return;
    }
    await controller.stopAllPlayback();
    await controller.stopPreviewPlayback();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => StartupSplashPage(
          controller: controller,
          initialized: true,
        ),
      ),
    );
  }

  Future<void> _showModeDescriptionDialog(PlayMode mode) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151522),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFFFF2A85), width: 1.2),
        ),
        title: Row(
          children: [
            const Icon(Icons.info_outline, color: Color(0xFFFF2A85), size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${_modeLabel(mode)} モード',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          _modeDescription(mode),
          style: const TextStyle(fontSize: 13.5, height: 1.6, color: Colors.white70),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFF2A85),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAutoTimerPatternDescriptionDialog(
    AutoTimerPattern pattern,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151522),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFF00F0FF), width: 1.2),
        ),
        title: Row(
          children: [
            Icon(
              _autoTimerPatternIcon(pattern),
              color: const Color(0xFF00F0FF),
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '自動タイマー：${_autoTimerPatternLabel(pattern)}',
                style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          '${_autoTimerPatternDescription(pattern)}\n\n※ 切り替えを押すと再生中の音は止まり、そのあと押したボタンから適用されます。',
          style: const TextStyle(fontSize: 13, height: 1.6, color: Colors.white70),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF00F0FF),
              foregroundColor: Colors.black,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _showAppGuideDialog() async {
    if (!await _handleSelectionDeleteOnScreenSwitch()) {
      return;
    }
    final lang = controller.appLanguage;
    final rules = localizedGuideRules(lang);
    GuideRuleItem? selectedRule;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (sCtx, setLocal) => AlertDialog(
          backgroundColor: const Color(0xFF151522),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFF00F0FF), width: 1.2),
          ),
          title: Row(
            children: [
              const Icon(Icons.album, color: Color(0xFF00F0FF), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  selectedRule == null
                      ? MuseumController.tr(lang, 'guide_list_title')
                      : selectedRule!.title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () async {
                  Navigator.pop(ctx);
                  await _returnToTitleScreen();
                },
                icon: const Icon(Icons.home, size: 16, color: Color(0xFFFF2A85)),
                label: Text(
                  MuseumController.tr(lang, 'back_to_title'),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFF2A85),
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: selectedRule == null
                ? ListView.separated(
                    shrinkWrap: true,
                    itemCount: rules.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 8,
                      color: Colors.white12,
                    ),
                    itemBuilder: (_, idx) {
                      final rule = rules[idx];
                      return ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        title: Text(
                          rule.title,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00F0FF),
                          ),
                        ),
                        subtitle: Text(
                          rule.summary,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Colors.white70,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: Colors.white54,
                          size: 18,
                        ),
                        onTap: () => setLocal(() => selectedRule = rule),
                      );
                    },
                  )
                : SingleChildScrollView(
                    child: Text(
                      selectedRule!.body,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.6,
                        color: Colors.white70,
                      ),
                    ),
                  ),
          ),
          actionsAlignment: MainAxisAlignment.spaceBetween,
          actions: [
            if (selectedRule != null)
              TextButton.icon(
                onPressed: () => setLocal(() => selectedRule = null),
                icon: const Icon(Icons.arrow_back, size: 16),
                label: Text(MuseumController.tr(lang, 'back_to_list')),
              )
            else
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GuideRuleListPage(language: lang),
                    ),
                  );
                },
                icon: const Icon(Icons.menu_book, size: 16),
                label: Text(MuseumController.tr(lang, 'guide_detail')),
              ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF00F0FF),
                foregroundColor: Colors.black,
              ),
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                MuseumController.tr(lang, 'close'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRenameTabDialog(LabelModel tab) async {
    if (controller.isSelectionDeleteMode) {
      _showBriefToast('選択削除中です。', seconds: 2);
      return;
    }
    final nameCtrl = TextEditingController(text: tab.name);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: const Color(0xFF151522),
          title: const Text('タブ名を変更'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: '例: #ねこ# や いや#ねこ#し',
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '※ #...# で囲んだ文字は表示から消えます。\n※ #ねこ# を含めると背景が猫背景に変わります。',
                style: TextStyle(fontSize: 11.5, color: Colors.white60, height: 1.4),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () {
                final raw = nameCtrl.text;
                if (raw.trim().isEmpty) return;
                controller.renameTab(tab.id, raw);
                Navigator.pop(ctx);
              },
              child: const Text('変更'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCostumeShopDialog() async {
    if (!await _handleSelectionDeleteOnScreenSwitch()) {
      return;
    }
    await showCostumeShopDialog(
      context: context,
      controller: controller,
      silenceOtherAudio: () async {
        await controller.stopAllPlayback();
        await controller.stopPreviewPlayback();
      },
    );
  }

  Future<void> _showAdOrPurchaseButtonsDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: const Color(0xFF151522),
          title: const Text('手元のボタン枠が足りません'),
          content: const Text(
            '30秒広告を見るとボタン枠が2個追加されます。\n購入するとこのタブが上限20個まで拡張されます。',
            style: TextStyle(fontSize: 13.5, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('閉じる'),
            ),
            OutlinedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await _runSimulated30SecAdDialog(
                  onCompleted: () => controller.grantExtraButtonsForCurrentTab(
                    fullPurchase: false,
                  ),
                );
              },
              child: const Text('30秒広告（+2個）'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await controller.grantExtraButtonsForCurrentTab(
                  fullPurchase: true,
                );
              },
              child: const Text('購入（満20個）'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _runSimulated30SecAdDialog({
    required Future<void> Function() onCompleted,
  }) async {
    int secLeft = 30;
    Timer? timer;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: StatefulBuilder(
          builder: (sCtx, setLocal) {
            timer ??= Timer.periodic(const Duration(seconds: 1), (t) {
              if (secLeft <= 1) {
                t.cancel();
                if (Navigator.of(ctx).canPop()) {
                  Navigator.of(ctx).pop();
                }
              } else {
                setLocal(() => secLeft--);
              }
            });

            return AlertDialog(
              backgroundColor: const Color(0xFF151522),
              title: const Text('広告再生中（モック）'),
              content: Text(
                '残り $secLeft 秒...\n（※広告SDK連携時に差し替え可能な処理です）',
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
            );
          },
        ),
      ),
    );
    timer?.cancel();
    await onCompleted();
  }

  Future<void> _showAddTabDialog() async {
    if (controller.isSelectionDeleteMode) {
      _showBriefToast('選択削除中です。', seconds: 2);
      return;
    }
    final nameCtrl = TextEditingController();
    final isDj = controller.currentMode == PlayMode.dj;
    final isRevival = controller.currentMode == PlayMode.revival;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: const Color(0xFF151522),
          title: Text(
            isRevival
                ? 'リバイバルタブを購入（最大12個）'
                : (isDj ? 'DJ専用タブを追加' : '新しいタブを追加'),
          ),
          content: TextField(
            controller: nameCtrl,
            autofocus: true,
            decoration: InputDecoration(
              hintText: isRevival
                  ? '例: リバイバル${controller.revivalLabels.length + 1}'
                  : (isDj ? '例: 鍵盤セットA' : '例: #ねこ# や ボス戦'),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('キャンセル'),
            ),
            if (!isRevival)
              OutlinedButton(
                onPressed: () async {
                  final text = nameCtrl.text.trim();
                  if (text.isEmpty) return;
                  Navigator.pop(ctx);
                  await _runSimulated30SecAdDialog(
                    onCompleted: () => controller.addLabelWithOption(
                      name: text,
                      fullCapacityPurchase: false,
                    ),
                  );
                },
                child: const Text('広告で追加（4個所持）'),
              ),
            FilledButton(
              onPressed: () async {
                final text = nameCtrl.text.trim();
                if (isRevival) {
                  Navigator.pop(ctx);
                  await controller.purchaseNewRevivalTab(name: text);
                  return;
                }
                if (text.isEmpty) return;
                Navigator.pop(ctx);
                await controller.addLabelWithOption(
                  name: text,
                  fullCapacityPurchase: true,
                );
              },
              child: Text(isRevival ? '購入して追加' : '購入で追加（満20個）'),
            ),
          ],
        ),
      ),
    );
  }

  Future<CostumeItemModel?> _pickOwnedCostumeDialog() async {
    final animalTabs = controller.shopAnimalTabs;
    if (animalTabs.isEmpty) return null;

    await controller.stopAllPlayback();
    await controller.stopPreviewPlayback();
    if (!mounted) return null;

    String selectedAnimal = animalTabs.first.animalId;
    bool ownedOnly = controller.showOwnedCostumesOnly;

    final picked = await showDialog<CostumeItemModel>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: StatefulBuilder(
          builder: (sCtx, setLocal) {
            final allVoiceItems = controller.shopItemsForAnimal(
              selectedAnimal,
              category: CostumeCategory.voice,
            );
            final allSongItems = controller.shopItemsForAnimal(
              selectedAnimal,
              category: CostumeCategory.song,
            );

            final voiceItems = ownedOnly
                ? allVoiceItems
                    .where((item) => controller.isCostumeOwned(item.id))
                    .toList()
                : allVoiceItems;
            final songItems = ownedOnly
                ? allSongItems
                    .where((item) => controller.isCostumeOwned(item.id))
                    .toList()
                : allSongItems;

            Widget buildSelectCard(CostumeItemModel item) {
              final owned = controller.isCostumeOwned(item.id);
              final isPlayingThis = controller.previewingItemId == item.id;
              final activeAsset = item.category == CostumeCategory.song
                  ? 'assets/images/button_red_active_cat2.gif'
                  : 'assets/images/button_red_active_cat.gif';

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () async {
                  await controller.previewAudio(
                    filePath: item.assetPath,
                    isAsset: true,
                    seekMs: item.defaultStartMs,
                    volume: 1.0,
                    durationMs: 3000,
                    itemId: item.id,
                  );
                  if (sCtx.mounted) setLocal(() {});
                },
                onDoubleTap: owned
                    ? () async {
                        await controller.stopPreviewPlayback();
                        if (ctx.mounted) Navigator.pop(ctx, item);
                      }
                    : null,
                child: Opacity(
                  opacity: owned ? 1.0 : 0.42,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D1D2E),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isPlayingThis
                            ? const Color(0xFFFF2A85)
                            : (owned
                                ? const Color(0xFF00F0FF)
                                : Colors.white24),
                        width: isPlayingThis ? 1.8 : 1.0,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: 58,
                          child: Image.asset(
                            isPlayingThis
                                ? activeAsset
                                : 'assets/images/button_red_normal_cat.png',
                            fit: BoxFit.contain,
                            gaplessPlayback: true,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.pets,
                              color: Color(0xFFFF2A85),
                              size: 30,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          owned ? '購入済' : '未購入',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: owned
                                ? const Color(0xFF00F0FF)
                                : Colors.white38,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            Widget buildThreeColumnSection(
              String sectionTitle,
              List<CostumeItemModel> list,
            ) {
              if (list.isEmpty) {
                return const SizedBox.shrink();
              }
              final rows = <Widget>[];
              for (int i = 0; i < list.length; i += 3) {
                final chunk = [
                  list[i],
                  if (i + 1 < list.length) list[i + 1],
                  if (i + 2 < list.length) list[i + 2],
                ];
                rows.add(
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int c = 0; c < 3; c++) ...[
                          if (c > 0) const SizedBox(width: 6),
                          Expanded(
                            child: c < chunk.length
                                ? buildSelectCard(chunk[c])
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sectionTitle,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00F0FF),
                    ),
                  ),
                  const SizedBox(height: 6),
                  ...rows,
                ],
              );
            }

            return AlertDialog(
              backgroundColor: const Color(0xFF151522),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text('着せ替えボタンの選択'),
                  SizedBox(height: 6),
                  Text(
                    '(※)ダブルタップで選択出来ます。',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00F0FF),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: animalTabs.map((tabInfo) {
                          final isSel = tabInfo.animalId == selectedAnimal;
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: ChoiceChip(
                              label: Text(tabInfo.label),
                              selected: isSel,
                              onSelected: (_) async {
                                await controller.stopHoldCostumePreview();
                                setLocal(
                                  () => selectedAnimal = tabInfo.animalId,
                                );
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 4),
                    InkWell(
                      onTap: () async {
                        final next = !ownedOnly;
                        setLocal(() => ownedOnly = next);
                        await controller.setShowOwnedCostumesOnly(next);
                      },
                      borderRadius: BorderRadius.circular(6),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 22,
                              height: 22,
                              child: Checkbox(
                                value: ownedOnly,
                                activeColor: const Color(0xFF00F0FF),
                                checkColor: Colors.black,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                onChanged: (val) async {
                                  final next = val ?? false;
                                  setLocal(() => ownedOnly = next);
                                  await controller
                                      .setShowOwnedCostumesOnly(next);
                                },
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              '購入済のみ表示',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Flexible(
                      child: (voiceItems.isEmpty && songItems.isEmpty)
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: Center(
                                child: Text(
                                  '購入済みのボタンがありません',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.white60,
                                  ),
                                ),
                              ),
                            )
                          : SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  buildThreeColumnSection('VOICE', voiceItems),
                                  if (voiceItems.isNotEmpty &&
                                      songItems.isNotEmpty)
                                    const SizedBox(height: 8),
                                  buildThreeColumnSection('SONG', songItems),
                                ],
                              ),
                            ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    await controller.stopHoldCostumePreview();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: const Text('キャンセル'),
                ),
              ],
            );
          },
        ),
      ),
    );

    await controller.stopHoldCostumePreview();
    return picked;
  }

  int _resolveFileDurationMs({
    required int? candidateDurationMs,
    int? rangeEndMs,
  }) {
    if (candidateDurationMs != null && candidateDurationMs > 0) {
      return max<int>(500, candidateDurationMs);
    }
    if (rangeEndMs != null && rangeEndMs > 0) {
      return max<int>(500, rangeEndMs);
    }
    return 60000;
  }

  Future<void> _showCostumeVolumeOnlyDialog({
    required String dialogTitle,
    required String filePath,
    required bool isAsset,
    required int seekMs,
    required double initialVolume,
    bool showDjTimedSwitch = false,
    DjButtonPlayType initialDjPlayType = DjButtonPlayType.hold,
    required Future<void> Function(
      double volume,
      DjButtonPlayType djPlayType,
    ) onSave,
    Future<void> Function()? onDelete,
  }) async {
    await controller.stopAllPlayback();
    double vol = initialVolume.clamp(0.0, 1.0);
    bool isTimed = initialDjPlayType == DjButtonPlayType.timed;
    Timer? debounce;

    void schedulePreview(double nextVol) {
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 120), () {
        controller.previewAudio(
          filePath: filePath,
          isAsset: isAsset,
          seekMs: seekMs,
          volume: nextVol,
          durationMs: 2500,
        );
      });
    }

    schedulePreview(vol);

    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: StatefulBuilder(
          builder: (sCtx, setLocal) => AlertDialog(
            backgroundColor: const Color(0xFF151522),
            title: Text(dialogTitle),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showDjTimedSwitch) ...[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('指定時間再生'),
                    subtitle: Text(
                      isTimed
                          ? 'ON: タッチで指定時間再生（既定値）'
                          : 'OFF: 押している間（長押し）再生',
                    ),
                    value: isTimed,
                    onChanged: (v) {
                      setLocal(() => isTimed = v);
                    },
                  ),
                  const SizedBox(height: 6),
                ],
                Text('音量: ${(vol * 100).round()}%'),
                Slider(
                  min: 0.0,
                  max: 1.0,
                  value: vol,
                  onChanged: (v) {
                    setLocal(() => vol = v);
                    schedulePreview(vol);
                  },
                ),
                if (onDelete != null) ...[
                  const Divider(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.redAccent,
                        side: const BorderSide(color: Colors.redAccent),
                      ),
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: ctx,
                          barrierDismissible: false,
                          builder: (cCtx) => PopScope(
                            canPop: false,
                            child: AlertDialog(
                              backgroundColor: const Color(0xFF1B1B2B),
                              title: const Text('ボタンの削除'),
                              content: Text('「$dialogTitle」を削除しますか？'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(cCtx, false),
                                  child: const Text('キャンセル'),
                                ),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.redAccent,
                                  ),
                                  onPressed: () => Navigator.pop(cCtx, true),
                                  child: const Text('削除する'),
                                ),
                              ],
                            ),
                          ),
                        );
                        if (confirm == true && ctx.mounted) {
                          Navigator.pop(ctx, 'delete');
                        }
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('このボタンを削除'),
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, 'cancel'),
                child: const Text('キャンセル'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, 'save'),
                child: const Text('保存'),
              ),
            ],
          ),
        ),
      ),
    );

    debounce?.cancel();
    await controller.stopPreviewPlayback();

    if (result == 'delete' && onDelete != null) {
      await onDelete();
    } else if (result == 'save') {
      final nextPlayType = showDjTimedSwitch
          ? (isTimed ? DjButtonPlayType.timed : DjButtonPlayType.hold)
          : initialDjPlayType;
      await onSave(vol, nextPlayType);
    }
  }

  Future<void> _onPlaceButtonPressed() async {
    if (controller.isSelectionDeleteMode) {
      _showBriefToast('選択削除中です。', seconds: 2);
      return;
    }
    final lbl = controller.currentLabel;
    if (lbl.remainingButtons <= 0) {
      await _showAdOrPurchaseButtonsDialog();
      return;
    }

    PickedAudioCandidate? candidate;
    CostumeItemModel? costume;
    String? err;

    if (controller.hasAnyOwnedCostume) {
      final modeChoice = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: const Color(0xFF151522),
            title: const Text(
              'ボタン登録方法を選択',
              textAlign: TextAlign.center,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  '端末の音源を選ぶか、購入済みの着せ替えボタンを選んでください。',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13.5, height: 1.5),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: 210,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFF2A85),
                      foregroundColor: Colors.white,
                      alignment: Alignment.center,
                    ),
                    onPressed: () => Navigator.pop(ctx, 'file'),
                    child: const Text(
                      '端末から選ぶ',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 210,
                  height: 48,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF00F0FF),
                      foregroundColor: Colors.black,
                      alignment: Alignment.center,
                    ),
                    onPressed: () => Navigator.pop(ctx, 'costume'),
                    child: const Text(
                      '着せ替えから選ぶ',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: 210,
                  height: 48,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white38),
                      alignment: Alignment.center,
                    ),
                    onPressed: () => Navigator.pop(ctx, 'cancel'),
                    child: const Text(
                      'キャンセル',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      if (modeChoice == null || modeChoice == 'cancel' || !mounted) return;

      if (modeChoice == 'costume') {
        costume = await _pickOwnedCostumeDialog();
        if (costume == null || !mounted) return;
        candidate = controller.candidateFromCostume(costume);
      } else {
        (candidate, err) = await controller.pickAudioFile();
      }
    } else {
      (candidate, err) = await controller.pickAudioFile();
    }

    if (err != null && mounted) {
      showCenterFrontNotice(context, err, seconds: 2);
      return;
    }
    if (candidate == null || !mounted) return;

    final isDj = controller.currentMode == PlayMode.dj;
    final int fileDurationMs = _resolveFileDurationMs(
      candidateDurationMs: candidate.durationMs,
      rangeEndMs: costume?.defaultEndMs,
    );

    if (costume != null) {
      final int startMs = costume.defaultStartMs.clamp(0, fileDurationMs).toInt();
      final int endMs = (costume.defaultEndMs ?? fileDurationMs)
          .clamp(startMs, fileDurationMs)
          .toInt();
      await _showCostumeVolumeOnlyDialog(
        dialogTitle: '${costume.title} の音量設定',
        filePath: candidate.filePath,
        isAsset: candidate.isAsset,
        seekMs: startMs,
        initialVolume: 1.0,
        showDjTimedSwitch: isDj,
        initialDjPlayType: DjButtonPlayType.hold,
        onSave: (vol, djPlayType) async {
          await controller.placeButtonInCurrentLabel(
            candidate: candidate!,
            title: costume!.title,
            dopagakiRandom: false,
            rangeStartMs: startMs,
            rangeEndMs: endMs,
            volume: vol,
            djPlayType: isDj ? djPlayType : DjButtonPlayType.hold,
            djTouchDurationMs: 1500,
            costumeId: costume.id,
            normalAssetPath: costume.normalAssetPath,
            activeAssetPath: costume.activeAssetPath,
          );
        },
      );
      return;
    }

    final double timelineMaxSec = fileDurationMs / 1000.0;

    await _showButtonConfigDialog(
      dialogTitle: 'ボタンを配置',
      filePath: candidate.filePath,
      isAsset: candidate.isAsset,
      isDjTab: isDj,
      lockRange: false,
      initialTitle: candidate.title,
      initialDopagakiRandom: false,
      initialStartSec: 0.0,
      initialEndSec: timelineMaxSec,
      maxSec: timelineMaxSec,
      initialVolume: 1.0,
      initialDjPlayType: DjButtonPlayType.hold,
      initialDjTouchDurationMs: 1500,
      onSave: (
        title,
        dopagakiRandom,
        savedStartMs,
        savedEndMs,
        volume,
        djPlayType,
        djTouchDurationMs,
      ) async {
        await controller.placeButtonInCurrentLabel(
          candidate: candidate!,
          title: title,
          dopagakiRandom: dopagakiRandom,
          rangeStartMs: savedStartMs.clamp(0, fileDurationMs).toInt(),
          rangeEndMs: savedEndMs?.clamp(0, fileDurationMs).toInt(),
          volume: volume,
          djPlayType: djPlayType,
          djTouchDurationMs: djTouchDurationMs,
        );
      },
    );
  }

  Future<void> _openButtonSettings(SoundButtonModel btn) async {
    if (controller.isSelectionDeleteMode) {
      _showBriefToast('選択削除中です。', seconds: 2);
      return;
    }
    final isDj = controller.currentMode == PlayMode.dj;
    if (btn.isCostumeLocked) {
      await _showCostumeVolumeOnlyDialog(
        dialogTitle: btn.title,
        filePath: btn.filePath,
        isAsset: btn.isAsset,
        seekMs: max<int>(0, btn.rangeStartMs),
        initialVolume: btn.volume,
        showDjTimedSwitch: isDj,
        initialDjPlayType: btn.djPlayType,
        onSave: (vol, djPlayType) async {
          controller.updateButtonSettings(
            btn.id,
            title: btn.title,
            dopagakiRandom: false,
            rangeStartMs: btn.rangeStartMs,
            rangeEndMs: btn.rangeEndMs,
            volume: vol,
            djPlayType: isDj ? djPlayType : btn.djPlayType,
            djTouchDurationMs: btn.djTouchDurationMs,
          );
        },
        onDelete: () async {
          await controller.deleteButton(btn.id);
        },
      );
      return;
    }

    final int fileDurationMs = _resolveFileDurationMs(
      candidateDurationMs: btn.durationMs,
      rangeEndMs: btn.rangeEndMs,
    );
    final double timelineMaxSec = fileDurationMs / 1000.0;

    final int safeStartMs = btn.rangeStartMs.clamp(0, fileDurationMs).toInt();
    final int safeEndMs = (btn.rangeEndMs ?? fileDurationMs)
        .clamp(safeStartMs, fileDurationMs)
        .toInt();

    await _showButtonConfigDialog(
      dialogTitle: '${btn.title} の設定',
      filePath: btn.filePath,
      isAsset: btn.isAsset,
      isDjTab: isDj,
      lockRange: false,
      initialTitle: btn.title,
      initialDopagakiRandom: btn.dopagakiRandom,
      initialStartSec: safeStartMs / 1000.0,
      initialEndSec: safeEndMs / 1000.0,
      maxSec: timelineMaxSec,
      initialVolume: btn.volume,
      initialDjPlayType: btn.djPlayType,
      initialDjTouchDurationMs: btn.djTouchDurationMs,
      onSave: (
        title,
        dopagakiRandom,
        savedStartMs,
        savedEndMs,
        volume,
        djPlayType,
        djTouchDurationMs,
      ) async {
        controller.updateButtonSettings(
          btn.id,
          title: title,
          dopagakiRandom: dopagakiRandom,
          rangeStartMs: savedStartMs.clamp(0, fileDurationMs).toInt(),
          rangeEndMs: savedEndMs?.clamp(0, fileDurationMs).toInt(),
          volume: volume,
          djPlayType: djPlayType,
          djTouchDurationMs: djTouchDurationMs,
        );
      },
      onDelete: () async {
        await controller.deleteButton(btn.id);
      },
    );
  }

  Future<void> _showButtonConfigDialog({
    required String dialogTitle,
    required String filePath,
    required bool isAsset,
    required bool isDjTab,
    required bool lockRange,
    required String initialTitle,
    required bool initialDopagakiRandom,
    required double initialStartSec,
    required double initialEndSec,
    required double maxSec,
    required double initialVolume,
    required DjButtonPlayType initialDjPlayType,
    required int initialDjTouchDurationMs,
    required Future<void> Function(
      String title,
      bool dopagakiRandom,
      int rangeStartMs,
      int? rangeEndMs,
      double volume,
      DjButtonPlayType djPlayType,
      int djTouchDurationMs,
    ) onSave,
    Future<void> Function()? onDelete,
  }) async {
    await controller.stopAllPlayback();

    final titleCtrl = TextEditingController(text: initialTitle);
    bool dopagakiRandom = isDjTab ? false : initialDopagakiRandom;
    final safeMaxSec = max<double>(0.5, maxSec);
    final effectiveGap = min<double>(0.5, safeMaxSec * 0.5);
    double startSec = initialStartSec
        .clamp(0.0, max<double>(0.0, safeMaxSec - effectiveGap))
        .toDouble();
    double endSec = initialEndSec
        .clamp(min<double>(safeMaxSec, startSec + effectiveGap), safeMaxSec)
        .toDouble();
    double volume = initialVolume.clamp(0.0, 1.0);
    bool isTimedPlay = initialDjPlayType == DjButtonPlayType.timed;

    double currentTimedMaxSec() {
      final spanSec = max<double>(0.1, endSec - startSec);
      return spanSec;
    }

    double djTouchSec = (initialDjTouchDurationMs / 1000.0)
        .clamp(0.1, currentTimedMaxSec())
        .toDouble();
    double lastPreviewPosSec = startSec;
    int? lastPreviewDurationMs;
    Timer? debounce;

    void schedulePreview(
      double seekSec,
      double vol, {
      int? durationMs,
    }) {
      lastPreviewPosSec = seekSec;
      lastPreviewDurationMs = durationMs;
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 120), () {
        controller.previewAudio(
          filePath: filePath,
          isAsset: isAsset,
          seekMs: (seekSec * 1000).round(),
          volume: vol,
          durationMs: durationMs,
        );
      });
    }

    schedulePreview(startSec, volume);

    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: StatefulBuilder(
          builder: (sCtx, setLocal) {
            final timedMaxSec = currentTimedMaxSec();
            final timedMinSec = min<double>(0.2, timedMaxSec);
            final clampedTouchSec =
                djTouchSec.clamp(timedMinSec, timedMaxSec).toDouble();
            if (clampedTouchSec != djTouchSec) {
              djTouchSec = clampedTouchSec;
            }
            final timedDivisions =
                max<int>(1, ((timedMaxSec - timedMinSec) * 10).round());

            return AlertDialog(
              backgroundColor: const Color(0xFF151522),
              title: Text(dialogTitle),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(labelText: 'ボタン名'),
                    ),
                    const SizedBox(height: 12),
                    if (isDjTab) ...[
                      GestureDetector(
                        onLongPress: () => _showControlDescriptionDialog(
                          title: '指定時間再生 / ホールド再生',
                          description:
                              'ONにすると、ボタンをタッチ（またはスライド通過）したときに設定した秒数ぶん独立して重ね再生します。\nOFFにすると、指で押している間だけ音が鳴り、離すと止まります。',
                        ),
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('指定時間再生（長押しで説明）'),
                          subtitle: Text(
                            isTimedPlay
                                ? 'ON: タッチ後に指定時間ぶん独立再生'
                                : 'OFF: 押している間（ホールド）再生',
                          ),
                          value: isTimedPlay,
                          onChanged: (v) {
                            setLocal(() => isTimedPlay = v);
                          },
                        ),
                      ),
                      if (isTimedPlay) ...[
                        const SizedBox(height: 8),
                        Text(
                          'タッチ後再生時間: ${djTouchSec.toStringAsFixed(1)}秒（最大 ${timedMaxSec.toStringAsFixed(1)}秒）',
                        ),
                        Slider(
                          min: timedMinSec,
                          max: max<double>(timedMinSec + 0.1, timedMaxSec),
                          divisions: timedDivisions,
                          value: clampedTouchSec,
                          onChanged: (v) {
                            setLocal(() => djTouchSec = v);
                            schedulePreview(
                              startSec,
                              volume,
                              durationMs: (v * 1000).round(),
                            );
                          },
                        ),
                      ],
                      const SizedBox(height: 10),
                    ],
                    if (lockRange)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          '着せ替え固定区間: 開始 ${startSec.toStringAsFixed(1)}秒 〜 終了 ${endSec.toStringAsFixed(1)}秒（変更不可）',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF00F0FF),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else
                      _AlignedRangeBar(
                        labelText: '再生区間（ファイル尺: ${safeMaxSec.toStringAsFixed(1)}秒）',
                        startValue: startSec,
                        endValue: endSec,
                        minBound: 0.0,
                        maxBound: safeMaxSec,
                        minGap: effectiveGap,
                        waveformLoader: () => controller.loadWaveformBars(
                          filePath: filePath,
                          isAsset: isAsset,
                          barCount: 64,
                        ),
                        summaryBuilder: (s, e) =>
                            '開始: ${s.toStringAsFixed(1)}秒  〜  終了: ${e.toStringAsFixed(1)}秒',
                        onChanged: (s, e, thumb) {
                          setLocal(() {
                            startSec = s;
                            endSec = e;
                            final nextMax = max<double>(0.1, e - s);
                            if (djTouchSec > nextMax) {
                              djTouchSec = nextMax;
                            }
                          });
                          if (thumb == 'start') {
                            final remainMs =
                                max<int>(200, ((e - s) * 1000).round());
                            schedulePreview(s, volume, durationMs: remainMs);
                          } else {
                            final seekSec = max<double>(s, e - 2.0);
                            final spanMs =
                                max<int>(200, ((e - seekSec) * 1000).round());
                            schedulePreview(
                              seekSec,
                              volume,
                              durationMs: spanMs,
                            );
                          }
                        },
                      ),
                    if (!isDjTab) ...[
                      GestureDetector(
                        onLongPress: () => _showControlDescriptionDialog(
                          title: 'ドパガキ機能（ランダム再生）',
                          description:
                              'ONにすると、ボタンを押すたびに指定した「開始位置〜終了位置」の間のランダムな位置から再生が始まります。\n毎回違うフレーズや頭出しで予想外の鳴らし方を楽しめます。',
                        ),
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('ドパガキ機能（ランダム再生）'),
                          subtitle: Text(
                            dopagakiRandom
                                ? 'ON: 開始位置〜終了位置の間でランダム再生（長押しで説明）'
                                : 'OFF: 開始位置から終了位置まで再生（長押しで説明）',
                          ),
                          value: dopagakiRandom,
                          onChanged: (v) {
                            setLocal(() {
                              dopagakiRandom = v;
                              if (dopagakiRandom && endSec < startSec + effectiveGap) {
                                endSec = min<double>(safeMaxSec, startSec + effectiveGap);
                              }
                            });
                            final remainMs =
                                max<int>(200, ((endSec - startSec) * 1000).round());
                            schedulePreview(
                              startSec,
                              volume,
                              durationMs: remainMs,
                            );
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text('音量: ${(volume * 100).round()}%'),
                    Slider(
                      min: 0.0,
                      max: 1.0,
                      value: volume,
                      onChanged: (v) {
                        setLocal(() => volume = v);
                        schedulePreview(
                          lastPreviewPosSec,
                          volume,
                          durationMs: lastPreviewDurationMs,
                        );
                      },
                    ),
                    if (onDelete != null) ...[
                      const Divider(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.redAccent,
                            side: const BorderSide(color: Colors.redAccent),
                          ),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: ctx,
                              barrierDismissible: false,
                              builder: (cCtx) => PopScope(
                                canPop: false,
                                child: AlertDialog(
                                  backgroundColor: const Color(0xFF1B1B2B),
                                  title: const Text('ボタンの削除'),
                                  content: Text(
                                    '「${titleCtrl.text}」を削除しますか？',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(cCtx, false),
                                      child: const Text('キャンセル'),
                                    ),
                                    FilledButton(
                                      style: FilledButton.styleFrom(
                                        backgroundColor: Colors.redAccent,
                                      ),
                                      onPressed: () =>
                                          Navigator.pop(cCtx, true),
                                      child: const Text('削除する'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                            if (confirm == true && ctx.mounted) {
                              Navigator.pop(ctx, 'delete');
                            }
                          },
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('このボタンを削除'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, 'cancel'),
                  child: const Text('キャンセル'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, 'save'),
                  child: const Text('保存'),
                ),
              ],
            );
          },
        ),
      ),
    );

    debounce?.cancel();
    await controller.stopPreviewPlayback();

    if (result == 'delete' && onDelete != null) {
      await onDelete();
    } else if (result == 'save') {
      final startMs = (startSec * 1000).round();
      final endMs = (endSec * 1000).round();
      final maxSpanMs = max<int>(100, endMs - startMs);
      final clampedTouchMs = min<int>(maxSpanMs, (djTouchSec * 1000).round());
      final resolvedDjPlayType =
          isTimedPlay ? DjButtonPlayType.timed : DjButtonPlayType.hold;
      await onSave(
        titleCtrl.text,
        isDjTab ? false : dopagakiRandom,
        startMs,
        endMs,
        volume,
        resolvedDjPlayType,
        clampedTouchMs,
      );
    }
  }

  Future<void> _showColumnPickerDialog() async {
    if (controller.isSelectionDeleteMode) {
      _showBriefToast('選択削除中です。', seconds: 2);
      return;
    }
    final selected = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: const Color(0xFF151522),
        title: const Text('列数を選択'),
        children: [2, 3, 4]
            .map(
              (c) => SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, c),
                child: Row(
                  children: [
                    Text('$c列', style: const TextStyle(fontSize: 15)),
                    const Spacer(),
                    if (controller.currentLabel.gridColumns == c)
                      const Icon(Icons.check, color: Color(0xFF00F0FF)),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
    if (selected != null) {
      controller.setGridColumns(selected);
    }
  }

  Future<void> _onSelectionDeleteButtonPressed() async {
    if (!controller.isSelectionDeleteMode) {
      await controller.enterSelectionDeleteMode();
      return;
    }
    final count = controller.selectedDeleteCount;
    if (count == 0) {
      controller.cancelSelectionDeleteMode();
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: const Color(0xFF151522),
          title: const Text('選択削除の確認'),
          content: Text('選択した $count 件を削除しますか？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('いいえ'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('はい'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      await controller.executeSelectionDelete();
      _showBriefToast('$count件削除しました', seconds: 2);
    } else {
      controller.cancelSelectionDeleteMode();
    }
  }

  Future<String?> _showRevivalTabPurchaseFlowDialog(
    BuildContext parentCtx,
  ) async {
    final askExpand = await showDialog<bool>(
      context: parentCtx,
      barrierDismissible: false,
      builder: (askCtx) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: const Color(0xFF1B1B2B),
          title: const Text('保存枠が満タン（12/12個）です'),
          content: const Text(
            '拡張しますか？\n新しいリバイバルタブを購入すると、このクリップをそのタブに保存できます。',
            style: TextStyle(fontSize: 13.5, height: 1.55),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(askCtx, false),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF2A85),
              ),
              onPressed: () => Navigator.pop(askCtx, true),
              child: const Text('拡張する'),
            ),
          ],
        ),
      ),
    );
    if (askExpand != true || !parentCtx.mounted) return null;

    final nextNum = controller.revivalLabels.length + 1;
    final tabNameCtrl = TextEditingController(text: 'リバイバル$nextNum');
    final boughtTab = await showDialog<LabelModel?>(
      context: parentCtx,
      barrierDismissible: false,
      builder: (buyCtx) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: const Color(0xFF1B1B2B),
          title: const Text('リバイバルタブ購入'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '新しいリバイバルタブ（最大12クリップ保存可）を購入します。',
                style: TextStyle(fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: tabNameCtrl,
                decoration: const InputDecoration(labelText: '新しいタブ名'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(buyCtx, null),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF00F0FF),
                foregroundColor: Colors.black,
              ),
              onPressed: () async {
                final createdTab = await controller.purchaseNewRevivalTab(
                  name: tabNameCtrl.text,
                );
                if (buyCtx.mounted) {
                  Navigator.pop(buyCtx, createdTab);
                }
              },
              child: const Text(
                '購入する',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
    return boughtTab?.id;
  }

  Future<void> _showRevivalClippingModal() async {
    if (_isClippingModalOpen) return;
    _isClippingModalOpen = true;
    try {
      await _showRevivalClippingModalInternal();
    } finally {
      _isClippingModalOpen = false;
    }
  }

  Future<void> _showRevivalClippingModalInternal() async {
    await controller.stopAllPlayback();
    if (!mounted) return;

    final events = controller.recordedEvents;
    final int totalRecordedMs = controller.totalRecordedTimelineMs;
    if (events.isEmpty || totalRecordedMs <= 0) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF151522),
          title: const Text('切り抜き対象がありません'),
          content: const Text(
            '録音中にボタンを押すと、鳴らした時間軸から選択した区間を切り抜いてリバイバルに保存できます。',
            style: TextStyle(fontSize: 13, height: 1.5),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    final double totalRecordedSec = max<double>(0.5, totalRecordedMs / 1000.0);
    final double effectiveGap = min<double>(0.5, totalRecordedSec * 0.5);
    double clipStartSec = 0.0;
    double clipEndSec = min<double>(
      MuseumController.maxClipDurationSec.toDouble(),
      totalRecordedSec,
    );

    String selectedRevivalTabId = controller.activeRevivalLabelId;
    if (!controller.revivalLabels.any((l) => l.id == selectedRevivalTabId) ||
        controller.isRevivalTabFull(selectedRevivalTabId)) {
      final available = controller.firstAvailableRevivalTab();
      if (available != null) {
        selectedRevivalTabId = available.id;
      } else {
        selectedRevivalTabId = controller.revivalLabels.first.id;
      }
    }

    int? lastSavedStartMs;
    int? lastSavedEndMs;
    String? lastSavedTabId;
    Timer? previewDebounce;

    void scheduleTimelinePreview(double sSec, double eSec) {
      previewDebounce?.cancel();
      previewDebounce = Timer(const Duration(milliseconds: 140), () {
        controller.previewRecordedTimeline(
          startOffsetMs: (sSec * 1000).round(),
          endOffsetMs: (eSec * 1000).round(),
        );
      });
    }

    scheduleTimelinePreview(clipStartSec, clipEndSec);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: StatefulBuilder(
          builder: (sCtx, setLocal) {
            final revTabs = controller.revivalLabels;

            return AlertDialog(
              backgroundColor: const Color(0xFF151522),
              title: const Text('録音を切り抜き'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _AlignedRangeBar(
                      labelText:
                          '録音時間: ${totalRecordedSec.toStringAsFixed(1)}秒',
                      startValue: clipStartSec,
                      endValue: clipEndSec,
                      minBound: 0.0,
                      maxBound: totalRecordedSec,
                      minGap: effectiveGap,
                      initialWaveformBars: controller.buildRecordedTimelineWaveformBars(
                        totalTimelineMs: totalRecordedMs,
                        barCount: 72,
                      ),
                      summaryBuilder: (s, e) =>
                          '開始: ${s.toStringAsFixed(1)}秒  〜  終了: ${e.toStringAsFixed(1)}秒（長さ: ${(e - s).toStringAsFixed(1)}秒）',
                      onChanged: (s, e, thumb) {
                        double nextS = s;
                        double nextE = e;
                        setLocal(() {
                          clipStartSec = nextS;
                          clipEndSec = nextE;
                        });
                        if (thumb == 'start') {
                          scheduleTimelinePreview(nextS, nextE);
                        } else {
                          final previewFrom = max<double>(nextS, nextE - 2.0);
                          scheduleTimelinePreview(previewFrom, nextE);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    if (revTabs.length >= 2) ...[
                      const Text(
                        '保存先リバイバルタブ（12個満タンのタブは選択不可）',
                        style: TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                      const SizedBox(height: 4),
                      DropdownButtonFormField<String>(
                        value: selectedRevivalTabId,
                        dropdownColor: const Color(0xFF1B1B2B),
                        items: revTabs.map((t) {
                          final count = controller.clipsForRevivalTab(t.id).length;
                          final isFull = controller.isRevivalTabFull(t.id);
                          final labelText =
                              MuseumController.formatTabDisplayName(t.name);
                          return DropdownMenuItem<String>(
                            value: t.id,
                            enabled: !isFull,
                            child: Text(
                              isFull
                                  ? '$labelText ($count/${MuseumController.maxRevivalClipsPerTab} 満タン)'
                                  : '$labelText ($count/${MuseumController.maxRevivalClipsPerTab})',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: isFull ? Colors.white38 : Colors.white,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null && !controller.isRevivalTabFull(val)) {
                            setLocal(() => selectedRevivalTabId = val);
                          }
                        },
                      ),
                      const SizedBox(height: 8),
                    ],
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            scheduleTimelinePreview(clipStartSec, clipEndSec);
                          },
                          icon: const Icon(Icons.play_arrow, size: 16),
                          label: const Text(
                            '区間を試聴',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '記録数: ${events.length}件',
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Colors.white60,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    final confirmClose = await showDialog<bool>(
                      context: ctx,
                      barrierDismissible: false,
                      builder: (closeCtx) => PopScope(
                        canPop: false,
                        child: AlertDialog(
                          backgroundColor: const Color(0xFF1B1B2B),
                          title: const Text('切り抜き画面を終了'),
                          content: const Text('切り抜き画面を終了しますか？'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(closeCtx, false),
                              child: const Text('キャンセル'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(closeCtx, true),
                              child: const Text('終了する'),
                            ),
                          ],
                        ),
                      ),
                    );
                    if (confirmClose == true) {
                      previewDebounce?.cancel();
                      await controller.stopRecordedTimelinePreview();
                      if (ctx.mounted) Navigator.pop(ctx);
                    }
                  },
                  child: const Text('閉じる'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFF2A85),
                  ),
                  onPressed: () async {
                    final int sMs = (clipStartSec * 1000).round();
                    final int eMs = (clipEndSec * 1000).round();

                    previewDebounce?.cancel();
                    await controller.stopRecordedTimelinePreview();
                    if (!ctx.mounted) return;

                    String resolvedTabId = selectedRevivalTabId;
                    if (controller.isRevivalTabFull(resolvedTabId)) {
                      final fallbackAvailable = controller.firstAvailableRevivalTab();
                      if (fallbackAvailable != null) {
                        resolvedTabId = fallbackAvailable.id;
                        setLocal(() {
                          selectedRevivalTabId = resolvedTabId;
                        });
                      } else {
                        final boughtTabId =
                            await _showRevivalTabPurchaseFlowDialog(ctx);
                        if (boughtTabId == null) {
                          return;
                        }
                        resolvedTabId = boughtTabId;
                        setLocal(() {
                          selectedRevivalTabId = resolvedTabId;
                        });
                      }
                    }

                    if (lastSavedStartMs != null &&
                        lastSavedEndMs != null &&
                        lastSavedTabId != null &&
                        lastSavedStartMs == sMs &&
                        lastSavedEndMs == eMs &&
                        lastSavedTabId == resolvedTabId) {
                      _showBriefToast('保存済みです', seconds: 2);
                      return;
                    }

                    final nameCtrl = TextEditingController();
                    final confirmedName = await showDialog<String>(
                      context: ctx,
                      barrierDismissible: false,
                      builder: (nameCtx) => PopScope(
                        canPop: false,
                        child: AlertDialog(
                          backgroundColor: const Color(0xFF1B1B2B),
                          title: const Text('クリップ名を入力（任意）'),
                          content: TextField(
                            controller: nameCtrl,
                            autofocus: true,
                            decoration: InputDecoration(
                              hintText:
                                  '例: 奇跡の瞬間 ${controller.revivalClips.length + 1}',
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(nameCtx, null),
                              child: const Text('キャンセル'),
                            ),
                            FilledButton(
                              onPressed: () =>
                                  Navigator.pop(nameCtx, nameCtrl.text),
                              child: const Text('保存する'),
                            ),
                          ],
                        ),
                      ),
                    );

                    if (confirmedName == null) return;

                    try {
                      final created = await controller.createClipFromRecordedEvents(
                        customTitle: confirmedName,
                        targetTabId: resolvedTabId,
                        clipStartOffsetMs: sMs,
                        clipEndOffsetMs: eMs,
                      );
                      if (created != null) {
                        lastSavedStartMs = sMs;
                        lastSavedEndMs = eMs;
                        lastSavedTabId = resolvedTabId;
                        if (controller.isRevivalTabFull(resolvedTabId)) {
                          final nextAvailable = controller.firstAvailableRevivalTab();
                          if (nextAvailable != null) {
                            setLocal(() {
                              selectedRevivalTabId = nextAvailable.id;
                            });
                          }
                        }
                        _showBriefToast('リバイバルに保存しました', seconds: 2);
                        if (ctx.mounted) Navigator.pop(ctx);
                      } else {
                        _showBriefToast('選択した区間に音声がありません', seconds: 3);
                      }
                    } catch (error) {
                      _showBriefToast('クリップの保存に失敗しました: $error', seconds: 4);
                    }
                  },
                  child: const Text('保存'),
                ),
              ],
            );
          },
        ),
      ),
    );

    previewDebounce?.cancel();
    await controller.stopRecordedTimelinePreview();
  }

  Future<void> _openRevivalClipSettings(RevivalClipModel clip) async {
    if (controller.isSelectionDeleteMode) {
      _showBriefToast('選択削除中です。', seconds: 2);
      return;
    }
    await controller.stopAllPlayback();
    await controller.stopPreviewPlayback();

    double vol = clip.volume.clamp(0.0, 1.0);
    Timer? debounce;

    void scheduleClipPreview(double nextVol) {
      debounce?.cancel();
      debounce = Timer(const Duration(milliseconds: 140), () {
        unawaited(controller.previewRevivalClipWithVolume(clip, nextVol));
      });
    }

    scheduleClipPreview(vol);

    final titleCtrl = TextEditingController(text: clip.title);

    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: StatefulBuilder(
          builder: (sCtx, setLocal) => AlertDialog(
            backgroundColor: const Color(0xFF151522),
            title: const Text('ボタン設定'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'ボタン名',
                  ),
                ),
                const SizedBox(height: 14),
                Text('音量: ${(vol * 100).round()}%'),
                Slider(
                  min: 0.0,
                  max: 1.0,
                  value: vol,
                  onChanged: (v) {
                    setLocal(() => vol = v);
                    scheduleClipPreview(v);
                  },
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                    ),
                    onPressed: () async {
                      debounce?.cancel();
                      await controller.stopPreviewPlayback();
                      if (!ctx.mounted) return;
                      final targetName = titleCtrl.text.trim().isNotEmpty
                          ? titleCtrl.text.trim()
                          : clip.title;
                      final confirm = await showDialog<bool>(
                        context: ctx,
                        barrierDismissible: false,
                        builder: (cCtx) => PopScope(
                          canPop: false,
                          child: AlertDialog(
                            backgroundColor: const Color(0xFF1B1B2B),
                            title: const Text('ボタンの削除'),
                            content: Text('「$targetName」を削除しますか？'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(cCtx, false),
                                child: const Text('キャンセル'),
                              ),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.redAccent,
                                ),
                                onPressed: () => Navigator.pop(cCtx, true),
                                child: const Text('削除する'),
                              ),
                            ],
                          ),
                        ),
                      );
                      if (confirm == true && ctx.mounted) {
                        Navigator.pop(ctx, 'delete');
                      }
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('このボタンを削除'),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  debounce?.cancel();
                  await controller.stopAllPlayback();
                  if (ctx.mounted) Navigator.pop(ctx, 'cancel');
                },
                child: const Text('キャンセル'),
              ),
              FilledButton(
                onPressed: () async {
                  debounce?.cancel();
                  await controller.stopAllPlayback();
                  controller.updateRevivalClip(
                    clip.id,
                    title: titleCtrl.text,
                    volume: vol,
                  );
                  if (ctx.mounted) Navigator.pop(ctx, 'save');
                },
                child: const Text('保存'),
              ),
            ],
          ),
        ),
      ),
    );

    debounce?.cancel();
    await controller.stopPreviewPlayback();
    await controller.stopAllPlayback();

    if (result == 'delete') {
      await controller.deleteRevivalClip(clip.id);
      if (mounted) {
        _showBriefToast('削除しました', seconds: 2);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final topHeight = controller.isFullScreen
        ? 36.0
        : max<double>(136.0, screenHeight * 0.16).toDouble();
    final bgAssetPath = controller.activeBackgroundAssetPath;

    return AnimatedBuilder(
      animation: Listenable.merge([_shakeController, _glitchController]),
      builder: (context, _) {
        final shakeDx = sin(_shakeController.value * pi * 6) *
            6.0 *
            (1.0 - _shakeController.value);
        final glitchOpacity = _glitchController.isAnimating
            ? (1.0 - _glitchController.value) * 0.18
            : 0.0;

        return PopScope(
          canPop: false,
          child: Scaffold(
            body: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  bgAssetPath,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: Color(0xFF0A0A10),
                  ),
                ),
                Container(
                  color: const Color(0xFF0A0A10).withOpacity(0.55),
                ),
                Transform.translate(
                  offset: Offset(shakeDx, 0),
                  child: SafeArea(
                    child: Column(
                      children: [
                        SizedBox(
                          height: topHeight,
                          child: _buildTopHeader(),
                        ),
                        _buildSubControlBar(),
                        Expanded(
                          child: Column(
                            children: [
                              if (controller.currentMode == PlayMode.autoTimer)
                                _buildAutoTimerBar(),
                              if (controller.currentMode == PlayMode.revival)
                                _buildRevivalPatternBar(),
                              Expanded(child: _buildMainContent()),
                              if (controller.currentMode != PlayMode.concert &&
                                  controller.currentMode != PlayMode.revival)
                                _buildBottomRightPlaceBar(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (glitchOpacity > 0.005)
                  IgnorePointer(
                    child: Container(
                      color: const Color(0xFFFF2A85).withOpacity(glitchOpacity),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopHeader() {
    if (controller.isFullScreen) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        color: const Color(0xFF12121D).withOpacity(0.85),
        child: Row(
          children: [
            GestureDetector(
              onLongPress: () => _showControlDescriptionDialog(
                title: 'メニュー / 遊び方一覧',
                description: 'タップすると遊び方一覧（11項目）やタイトル画面への戻り操作が開きます。',
              ),
              child: InkWell(
                onTap: _showAppGuideDialog,
                borderRadius: BorderRadius.circular(6),
                child: const Padding(
                  padding: EdgeInsets.only(right: 8, top: 4, bottom: 4),
                  child: Icon(Icons.menu, size: 19, color: Colors.white),
                ),
              ),
            ),
            const Expanded(
              child: Text(
                'ドパガキミュージアム',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
            GestureDetector(
              onLongPress: () => _showControlDescriptionDialog(
                title: '着せ替え SHOP',
                description:
                    'タップすると着せ替えSHOPが開きます。専用グラフィックと音声がセットになった猫ボタンなどを試聴（1日3回まで）・入手できます。',
              ),
              child: InkWell(
                onTap: _showCostumeShopDialog,
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    'SHOP',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFFF2A85),
                    ),
                  ),
                ),
              ),
            ),
            GestureDetector(
              onLongPress: () => _showControlDescriptionDialog(
                title: '全画面解除',
                description: 'タップすると全画面表示を解除し、上部のモード選択・タブバーを再表示します。',
              ),
              child: InkWell(
                onTap: () {
                  controller.toggleFullScreen();
                  _applySystemUi(controller.isFullScreen);
                },
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.fullscreen_exit,
                      size: 18,
                      color: Color(0xFF00F0FF),
                    ),
                    SizedBox(width: 4),
                    Text(
                      '全画面解除',
                      style: TextStyle(fontSize: 11, color: Color(0xFF00F0FF)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    final activeTabId = controller.currentLabel.id;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF12121D).withOpacity(0.85),
        border: const Border(bottom: BorderSide(color: Colors.white12)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            height: 24,
            child: Row(
              children: [
                GestureDetector(
                  onLongPress: () => _showControlDescriptionDialog(
                    title: 'メニュー / 遊び方一覧',
                    description: 'タップすると遊び方一覧（11項目）やタイトル画面への戻り操作が開きます。',
                  ),
                  child: InkWell(
                    onTap: _showAppGuideDialog,
                    borderRadius: BorderRadius.circular(6),
                    child: const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Icon(Icons.menu, size: 20, color: Colors.white),
                    ),
                  ),
                ),
                const Expanded(
                  child: Text(
                    'ドパガキミュージアム',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                  ),
                ),
                GestureDetector(
                  onLongPress: () => _showControlDescriptionDialog(
                    title: '着せ替え SHOP',
                    description:
                        'タップすると着せ替えSHOPが開きます。専用グラフィックと音声がセットになった猫ボタンなどを試聴（1日3回まで）・入手できます。',
                  ),
                  child: InkWell(
                    onTap: _showCostumeShopDialog,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        'SHOP',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFF2A85),
                        ),
                      ),
                    ),
                  ),
                ),
                GestureDetector(
                  onLongPress: () => _showControlDescriptionDialog(
                    title: '全画面表示',
                    description: 'タップすると上部ヘッダーを最小化し、ボタンエリアを広く表示します。',
                  ),
                  child: InkWell(
                    onTap: () {
                      controller.toggleFullScreen();
                      _applySystemUi(controller.isFullScreen);
                    },
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.fullscreen,
                          size: 17,
                          color: Color(0xFF00F0FF),
                        ),
                        SizedBox(width: 2),
                        Text(
                          '全画面',
                          style: TextStyle(fontSize: 11, color: Color(0xFF00F0FF)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: PlayMode.values.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (_, idx) {
                final mode = PlayMode.values[idx];
                final selected = controller.currentMode == mode;
                return GestureDetector(
                  onTap: () async {
                    if (!await _handleSelectionDeleteOnScreenSwitch()) {
                      return;
                    }
                    if (mode == PlayMode.concert) {
                      await controller.setPlayMode(PlayMode.concert);
                      await controller.cleanupEndedConcertTabs();
                      return;
                    }
                    final openClip = await controller.setPlayMode(mode);
                    if (openClip && mounted) {
                      await _showRevivalClippingModal();
                    }
                  },
                  onLongPress: () {
                    HapticFeedback.mediumImpact();
                    _showModeDescriptionDialog(mode);
                  },
                  child: Container(
                    width: 96,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E2E),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected
                            ? const Color(0xFFFF2A85)
                            : Colors.white24,
                        width: selected ? 2.0 : 1.0,
                      ),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          _modeAssetPath(mode),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                        if (!selected)
                          Container(
                            color: Colors.black.withOpacity(0.28),
                          ),
                        if (!selected)
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              color: Colors.black.withOpacity(0.68),
                              child: Text(
                                _modeLabel(mode),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(
            height: 20,
            child: Row(
              children: [
                Expanded(
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: controller.visibleTabs.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (_, idx) {
                      final tab = controller.visibleTabs[idx];
                      final isCurrent = tab.id == activeTabId;
                      final displayName =
                          MuseumController.formatTabDisplayName(tab.name);
                      return GestureDetector(
                        onTap: () async {
                          if (!await _handleSelectionDeleteOnScreenSwitch()) {
                            return;
                          }
                          if (controller.currentMode == PlayMode.concert) {
                            await controller.selectConcertTab(tab.id);
                          } else {
                            await controller.selectLabel(tab.id);
                          }
                        },
                        onDoubleTap: controller.currentMode == PlayMode.concert
                            ? null
                            : () => _showRenameTabDialog(tab),
                        onLongPress: () => _showControlDescriptionDialog(
                          title: 'タブ「$displayName」',
                          description: controller.currentMode == PlayMode.concert
                              ? '開催中コンサートの専用タブです。タップで該当コンサートのステージに切り替えます。'
                              : 'タップでタブを切り替え、ダブルタップでタブ名を変更できます。\nタブ名に #ねこ# を含めると背景が猫背景に変わります。',
                        ),
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? const Color(0xFF00F0FF).withOpacity(0.18)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            displayName,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: isCurrent
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isCurrent
                                  ? const Color(0xFF00F0FF)
                                  : Colors.white70,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                GestureDetector(
                  onLongPress: () => _showControlDescriptionDialog(
                    title: 'タブ追加（+）',
                    description:
                        'タップすると現在のモードに新しいタブを追加できます（広告視聴または購入）。',
                  ),
                  child: InkWell(
                    onTap: _showAddTabDialog,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(Icons.add, size: 15, color: Colors.white70),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubControlBar() {
    if (controller.currentMode == PlayMode.concert) {
      return const SizedBox.shrink();
    }
    final lbl = controller.currentLabel;
    final isRevival = controller.currentMode == PlayMode.revival;
    final isSelDel = controller.isSelectionDeleteMode;
    final selCount = controller.selectedDeleteCount;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      color: const Color(0xFF0E0E17).withOpacity(0.82),
      child: Row(
        children: [
          if (!isRevival) ...[
            GestureDetector(
              onLongPress: () => _showControlDescriptionDialog(
                title: '録音 / 停止ボタン',
                description:
                    '「録音」を押すと鳴らしたボタンや再生区間のタイムログ記録を開始し、最大60秒で自動停止し、選択した区間をリバイバルモードに保存できます。',
              ),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: controller.isRecordingBuffer
                      ? Colors.orangeAccent
                      : const Color(0xFF23233A),
                  foregroundColor: controller.isRecordingBuffer
                      ? Colors.black
                      : Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                  minimumSize: const Size(0, 30),
                ),
                onPressed: () async {
                  if (controller.isSelectionDeleteMode) {
                    _showBriefToast('選択削除中です。', seconds: 2);
                    return;
                  }
                  final started = await controller.toggleBufferRecording();
                  if (started) {
                    _showBriefToast('録音を開始します', seconds: 1);
                  } else {
                    _showBriefToast('録音を終了します', seconds: 1);
                    if (mounted) {
                      await _showRevivalClippingModal();
                    }
                  }
                },
                icon: Icon(
                  controller.isRecordingBuffer
                      ? Icons.stop_circle
                      : Icons.fiber_manual_record,
                  size: 13,
                  color: controller.isRecordingBuffer
                      ? Colors.black
                      : Colors.redAccent,
                ),
                label: Text(
                  controller.isRecordingBuffer
                      ? '停止(${controller.recordedBufferSec}s)'
                      : (controller.recordingAutoStopped ? '切り抜きへ' : '録音'),
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 5),
          ],
          GestureDetector(
            onLongPress: () => _showControlDescriptionDialog(
              title: '停止ボタン',
              description:
                  '現在再生中のすべての音声や自動タイマーの再生を即座に一括停止します。',
            ),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD62839),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                minimumSize: const Size(0, 30),
              ),
              onPressed: () => controller.stopAllPlayback(),
              icon: const Icon(Icons.stop, size: 13),
              label: const Text(
                '停止',
                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 5),
          if (controller.currentMode != PlayMode.concert) ...[
            GestureDetector(
              onLongPress: () => _showControlDescriptionDialog(
                title: 'バックグラウンドボタン',
                description:
                    'このボタンを押したときだけバックグラウンド待機状態になり、再生中の音声や自動タイマー・リバイバルの連続再生を維持したまま画面を閉じることができます。復帰時は直前の画面に戻ります。',
              ),
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF00F0FF),
                  side: const BorderSide(color: Color(0xFF00F0FF)),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  minimumSize: const Size(0, 30),
                ),
                onPressed: () => unawaited(controller.sendAppToBackground()),
                icon: const Icon(Icons.nights_stay_outlined, size: 12),
                label: const Text(
                  'バックグラウンド',
                  style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
          const Spacer(),
          GestureDetector(
            onLongPress: () => _showControlDescriptionDialog(
              title: '選択削除ボタン',
              description:
                  'タップすると選択削除モードに切り替わります。消したいボタンやクリップを複数タップしてチェックを入れ、もう一度押すとまとめて削除できます。',
            ),
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: isSelDel
                    ? Colors.amberAccent
                    : const Color(0xFF2A2A42),
                foregroundColor: isSelDel ? Colors.black : Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(0, 30),
              ),
              onPressed: _onSelectionDeleteButtonPressed,
              child: Text(
                isSelDel ? '$selCount件削除' : '選択削除',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 5),
          GestureDetector(
            onLongPress: () => _showControlDescriptionDialog(
              title: '列数切り替えボタン',
              description:
                  '現在のタブのボタン表示列数を「2列」「3列」「4列」から選んで切り替えられます（タブごとに個別保存）。',
            ),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                minimumSize: const Size(0, 30),
              ),
              onPressed: _showColumnPickerDialog,
              child: Text(
                '列(${lbl.gridColumns})',
                style: const TextStyle(fontSize: 10.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAutoTimerBar() {
    final pattern = controller.autoTimerPattern;
    final patternLabel = _autoTimerPatternLabel(pattern);
    final patternIcon = _autoTimerPatternIcon(pattern);
    final playToEnd = controller.autoTimerPlayToEnd;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      color: const Color(0xFF181828).withOpacity(0.88),
      child: Row(
        children: [
          if (!playToEnd) ...[
            Text(
              '自動間隔: ${controller.autoIntervalSec}秒',
              style: const TextStyle(fontSize: 12),
            ),
            Expanded(
              child: Slider(
                min: 3,
                max: 120,
                value: controller.autoIntervalSec.toDouble(),
                onChanged: (v) => controller.setAutoIntervalSec(v.round()),
              ),
            ),
          ] else
            const Expanded(
              child: Text(
                '終了位置まで再生中',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00F0FF),
                ),
              ),
            ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () {
              if (controller.isSelectionDeleteMode) {
                _showBriefToast('選択削除中です。', seconds: 2);
                return;
              }
              unawaited(controller.toggleAutoTimerPlayToEnd());
            },
            onLongPress: () => _showControlDescriptionDialog(
              title: '終了位置まで再生',
              description:
                  'ONにすると秒数間隔スライダーを使わず、各ボタンに設定された「終了位置」まで再生しきってから自動的に次のボタンへ切り替わります。',
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(
                color: playToEnd
                    ? const Color(0xFF00F0FF).withOpacity(0.22)
                    : const Color(0xFF25253D),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: playToEnd
                      ? const Color(0xFF00F0FF)
                      : Colors.white30,
                  width: 1.0,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    playToEnd ? Icons.check_box : Icons.check_box_outline_blank,
                    size: 11,
                    color: playToEnd ? const Color(0xFF00F0FF) : Colors.white60,
                  ),
                  const SizedBox(width: 2),
                  const Text(
                    '終了位置\nまで再生',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 8.0,
                      height: 1.1,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () {
              if (controller.isSelectionDeleteMode) {
                _showBriefToast('選択削除中です。', seconds: 2);
                return;
              }
              unawaited(controller.cycleAutoTimerPattern());
            },
            onLongPress: () {
              HapticFeedback.mediumImpact();
              unawaited(_showAutoTimerPatternDescriptionDialog(pattern));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF25253D),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF00F0FF).withOpacity(0.65),
                  width: 1.1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(patternIcon, size: 15, color: const Color(0xFF00F0FF)),
                  const SizedBox(width: 4),
                  Text(
                    patternLabel,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRevivalPatternBar() {
    final pattern = controller.revivalPattern;
    final patternLabel = _autoTimerPatternLabel(pattern);
    final patternIcon = _autoTimerPatternIcon(pattern);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      color: const Color(0xFF181828).withOpacity(0.88),
      child: Row(
        children: [
          const Text(
            'リバイバル再生',
            style: TextStyle(fontSize: 11.5, color: Colors.white70),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              if (controller.isSelectionDeleteMode) {
                _showBriefToast('選択削除中です。', seconds: 2);
                return;
              }
              unawaited(controller.cycleRevivalPattern());
            },
            onLongPress: () {
              HapticFeedback.mediumImpact();
              unawaited(_showAutoTimerPatternDescriptionDialog(pattern));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF25253D),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF00F0FF).withOpacity(0.65),
                  width: 1.1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(patternIcon, size: 15, color: const Color(0xFF00F0FF)),
                  const SizedBox(width: 4),
                  Text(
                    patternLabel,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomRightPlaceBar() {
    final remaining = controller.currentLabel.remainingButtons;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
      color: const Color(0xFF0E0E17).withOpacity(0.82),
      child: Row(
        children: [
          const Spacer(),
          GestureDetector(
            onLongPress: () => _showControlDescriptionDialog(
              title: '配置ボタン',
              description:
                  '現在のタブの空き枠に新しい音声ボタンを登録します。端末の音声ファイルまたはSHOPで購入済みの着せ替えボタンを選べます（長押しで説明）。',
            ),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF2A85),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                minimumSize: const Size(0, 32),
              ),
              onPressed: _onPlaceButtonPressed,
              icon: const Icon(Icons.add_box_outlined, size: 14),
              label: Text(
                '配置(残$remaining)',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }


  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    return '${mb.toStringAsFixed(2)} MB';
  }

  Future<void> _openConcertTicketBoothAndSelectDialog() async {
    await controller.cleanupEndedConcertTabs();
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: StatefulBuilder(
          builder: (sCtx, setLocal) {
            final tickets = controller.validConcertTicketCount;
            final expiry = controller.nearestConcertTicketExpiry;
            final packs = controller.concertPacks.values.toList();

            return AlertDialog(
              backgroundColor: const Color(0xFF151522),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Color(0xFF00F0FF), width: 1.3),
              ),
              title: const Row(
                children: [
                  Icon(Icons.confirmation_number, color: Color(0xFFFF2A85)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'チケット売り場＆コンサート選択',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1D1D2E),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '所持チケット: $tickets枚（入場時1枚消費・期限3日）',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF00F0FF),
                            ),
                          ),
                          if (expiry != null) ...[
                            const SizedBox(height: 3),
                            Text(
                              '最短期限: ${expiry.month}/${expiry.day} ${expiry.hour.toString().padLeft(2, '0')}:${expiry.minute.toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFFF2A85),
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () async {
                                Navigator.of(ctx).pop();
                                await _runSimulated30SecAdDialog(
                                  onCompleted: () async {
                                    await controller.grantConcertTicketFromAd();
                                    if (mounted) {
                                      _showBriefToast('チケットを1枚入手しました（期限3日）', seconds: 2);
                                    }
                                  },
                                );
                              },
                              icon: const Icon(Icons.ondemand_video, size: 17),
                              label: const Text(
                                '広告を見てチケット入手（+1枚）',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '開催中コンサート一覧',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (packs.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          '現在保存先にZIPがありません。',
                          style: TextStyle(fontSize: 12.5, color: Colors.white54),
                        ),
                      )
                    else
                      ...packs.map((pack) {
                        final hasZip = controller.availableStorageZipNames
                            .contains(pack.zipFileName);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1D1D2E),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: pack.isCompleted
                                  ? const Color(0xFF00F0FF).withOpacity(0.5)
                                  : Colors.white24,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      pack.tabName,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '${pack.zipFileName} (${_formatBytes(pack.fileSizeBytes)})',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.white60,
                                      ),
                                    ),
                                    if (!pack.isCompleted && pack.downloadedBytes > 0)
                                      Text(
                                        '途中経過: ${(pack.progressRatio * 100).round()}%（途中再開対応）',
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          color: Colors.amberAccent,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF00F0FF),
                                  foregroundColor: Colors.black,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                ),
                                onPressed: () async {
                                  Navigator.of(ctx).pop();
                                  await _onConcertSelectedForEntry(
                                    pack,
                                    hasZipInStorage: hasZip,
                                  );
                                },
                                child: Text(
                                  pack.isCompleted ? '入場' : 'DL確認',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('閉じる'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _onConcertSelectedForEntry(
    ConcertPackModel pack, {
    required bool hasZipInStorage,
  }) async {
    if (!hasZipInStorage) {
      await controller.cleanupEndedConcertTabs();
      _showBriefToast('保存先にZIPがないためコンサート終了として消去しました', seconds: 2);
      return;
    }

    if (controller.validConcertTicketCount <= 0) {
      _showBriefToast('チケットがありません。広告から入手してください', seconds: 2);
      await _openConcertTicketBoothAndSelectDialog();
      return;
    }

    if (!pack.isCompleted) {
      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: const Color(0xFF151522),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: Color(0xFFFFD54F), width: 1.4),
            ),
            title: const Text(
              'コンサートデータのダウンロード確認',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ZIP名（コンサート名）: ${pack.zipFileName}（${pack.tabName}）',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00F0FF),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ファイル容量: ${_formatBytes(pack.fileSizeBytes)}',
                    style: const TextStyle(fontSize: 12.5, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'このコンサートを楽しむにはデータのダウンロードが必要です。ダウンロードを開始しますか？',
                    style: TextStyle(fontSize: 12.5, height: 1.5, color: Colors.white70),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF221A26),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFFFD54F).withOpacity(0.7)),
                    ),
                    child: const Text(
                      MuseumController.concertExpirationNotice,
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.5,
                        color: Color(0xFFFFD54F),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('キャンセル'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFF2A85),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('ダウンロード開始'),
              ),
            ],
          ),
        ),
      );
      if (confirmed != true || !mounted) return;

      bool ok = await controller.downloadAndUnpackConcertPack(pack.concertId);
      while (!ok && mounted) {
        final retry = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (rCtx) => PopScope(
            canPop: false,
            child: AlertDialog(
              backgroundColor: const Color(0xFF151522),
              title: const Text('ダウンロード中断'),
              content: Text(
                '通信が不安定なため完了できませんでした（進捗: ${(controller.concertPacks[pack.concertId]?.progressRatio ?? 0) * 100 ~/ 1}%）。完了済み分を残して続きから再開できます。',
                style: const TextStyle(fontSize: 13, height: 1.5),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(rCtx).pop(false),
                  child: const Text('中断'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(rCtx).pop(true),
                  child: const Text('再試行'),
                ),
              ],
            ),
          ),
        );
        if (retry != true || !mounted) return;
        ok = await controller.downloadAndUnpackConcertPack(pack.concertId);
      }
    }

    final consumed = await controller.consumeOneConcertTicket();
    if (!consumed) {
      _showBriefToast('チケット消費に失敗しました', seconds: 2);
      return;
    }
    await controller.selectConcertTab(pack.concertId);
    if (mounted) {
      _showBriefToast('${pack.tabName} に入場しました（チケット1枚消費）', seconds: 2);
    }
  }

  Widget _buildConcertModeContent() {
    final stagePath = controller.activeConcertStageGifPath;
    final buttons = controller.currentLabel.buttons;
    final maxStageHeight = max<double>(
      140.0,
      min<double>(230.0, MediaQuery.of(context).size.height * 0.26),
    ).toDouble();

    return Column(
      children: [
        // Below tab bar: top-right always-visible toggle switch; ON shows stage GIF
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            children: [
              GestureDetector(
                onLongPress: () => _showControlDescriptionDialog(
                  title: 'チケット売り場',
                  description:
                      '広告を視聴して有効期限3日のコンサートチケットを入手したり、開催中のコンサートを選んで入場・ダウンロードできます。',
                ),
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    minimumSize: const Size(0, 28),
                  ),
                  onPressed: _openConcertTicketBoothAndSelectDialog,
                  icon: const Icon(Icons.confirmation_number, size: 15, color: Color(0xFFFF2A85)),
                  label: Text(
                    'チケット売り場（残${controller.validConcertTicketCount}枚）',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onLongPress: () => _showControlDescriptionDialog(
                  title: 'ステージ映像スイッチ',
                  description:
                      'コンサートステージGIFの表示/非表示を切り替えます。複数ステージ映像がある場合は切り替えごとに切り替わります。',
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '映像',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white70),
                    ),
                    Transform.scale(
                      scale: 0.8,
                      child: Switch(
                        value: controller.concertStageVisible,
                        activeColor: const Color(0xFF00F0FF),
                        onChanged: (val) => controller.setConcertStageVisible(val),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (controller.concertStageVisible && stagePath != null)
          Container(
            width: double.infinity,
            height: maxStageHeight,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.45),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.45)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                stagePath,
                fit: BoxFit.contain,
                gaplessPlayback: true,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ),
        const SizedBox(height: 6),
        Expanded(
          child: buttons.isEmpty
              ? Center(
                  child: TextButton(
                    onPressed: _openConcertTicketBoothAndSelectDialog,
                    child: const Text(
                      'チケット売り場からコンサートを選択してください',
                      style: TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold),
                    ),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(10, 4, 10, 20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.15,
                  ),
                  itemCount: buttons.length,
                  itemBuilder: (_, idx) {
                    final btn = buttons[idx];
                    final isOn = controller.isConcertButtonOn(btn.id) ||
                        controller.activeButtonIds.contains(btn.id);
                    return Column(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => controller.onConcertButtonTapped(btn),
                            child: _buildButtonPadGraphic(
                              isPlaying: isOn,
                              isHighlighted: isOn,
                              normalAssetPath: btn.normalAssetPath ?? 'concert_normal.png',
                              activeAssetPath: btn.activeAssetPath ?? 'concert_active.gif',
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 22,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: _MarqueeSingleLineText(text: btn.title),
                        ),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildMainContent() {
    if (controller.currentMode == PlayMode.concert) {
      return _buildConcertModeContent();
    }
    if (controller.currentMode == PlayMode.revival) {
      return _buildRevivalExhibitionGrid();
    }
    if (controller.currentMode == PlayMode.dj) {
      return _buildDjKeyboardGrid();
    }
    return _buildStandardButtonsGrid();
  }

  Widget _buildSelectionCheckboxBadge(bool checked) {
    return Positioned(
      top: 6,
      right: 6,
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: checked
              ? const Color(0xFFFF2A85)
              : Colors.black.withOpacity(0.65),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: checked ? Colors.white : const Color(0xFF00F0FF),
            width: 1.8,
          ),
        ),
        child: checked
            ? const Icon(Icons.check, size: 15, color: Colors.white)
            : null,
      ),
    );
  }

  Widget _buildButtonPadGraphic({
    required bool isPlaying,
    required bool isHighlighted,
    String? normalAssetPath,
    String? activeAssetPath,
  }) {
    final resolvedNormal = normalAssetPath ?? 'assets/images/button_red_normal.png';
    final resolvedActive = activeAssetPath ?? 'assets/images/button_red_active.gif';
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: isHighlighted
            ? [
                BoxShadow(
                  color: const Color(0xFF00F0FF).withOpacity(0.55),
                  blurRadius: 12,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.asset(
          isPlaying ? resolvedActive : resolvedNormal,
          fit: BoxFit.contain,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      ),
    );
  }

  Widget _buildSingleLineButtonTitle({
    required String title,
    required VoidCallback onDoubleTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onDoubleTap: onDoubleTap,
      child: Container(
        height: 22,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: _MarqueeSingleLineText(text: title),
      ),
    );
  }

  Widget _buildRevivalExhibitionGrid() {
    final clips = controller.currentRevivalClips;
    if (clips.isEmpty) {
      return const Center(
        child: Text(
          '他のモードで録音・切り抜き保存した\n録音から作成したクリップがここに展示されます',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, height: 1.5),
        ),
      );
    }

    final cols = controller.currentLabel.gridColumns;
    final isSelDel = controller.isSelectionDeleteMode;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 24),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: cols == 2 ? 1.15 : 0.98,
      ),
      itemCount: clips.length,
      itemBuilder: (_, idx) {
        final clip = clips[idx];
        final isPlaying = controller.playingRevivalClipId == clip.id;
        final isChecked = controller.isItemSelectedForDelete(clip.id);
        return Column(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  if (isSelDel) {
                    controller.toggleSelectionForDelete(clip.id);
                  } else {
                    controller.playRevivalClip(clip);
                  }
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildButtonPadGraphic(
                      isPlaying: isPlaying,
                      isHighlighted: isSelDel && isChecked,
                    ),
                    if (clip.isNew && !isSelDel)
                      Positioned(
                        top: 6,
                        left: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00F0FF),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'NEW',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    if (isSelDel) _buildSelectionCheckboxBadge(isChecked),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            _buildSingleLineButtonTitle(
              title: clip.title,
              onDoubleTap: () => _openRevivalClipSettings(clip),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDjKeyboardGrid() {
    final buttons = controller.currentLabel.buttons;
    final cols = controller.currentLabel.gridColumns;
    final isSelDel = controller.isSelectionDeleteMode;

    if (isSelDel) {
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 24),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: cols == 2 ? 1.15 : 0.98,
        ),
        itemCount: buttons.length,
        itemBuilder: (_, idx) {
          final btn = buttons[idx];
          final isChecked = controller.isItemSelectedForDelete(btn.id);
          return Column(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => controller.toggleSelectionForDelete(btn.id),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildButtonPadGraphic(
                        isPlaying: false,
                        isHighlighted: isChecked,
                        normalAssetPath: btn.normalAssetPath,
                        activeAssetPath: btn.activeAssetPath,
                      ),
                      _buildSelectionCheckboxBadge(isChecked),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              _buildSingleLineButtonTitle(
                title: btn.title,
                onDoubleTap: () => _openButtonSettings(btn),
              ),
            ],
          );
        },
      );
    }

    final keys = List.generate(buttons.length, (_) => GlobalKey());

    String? hitTestButtonId(Offset globalPos) {
      for (int i = 0; i < keys.length; i++) {
        final ctx = keys[i].currentContext;
        if (ctx == null) continue;
        final box = ctx.findRenderObject() as RenderBox?;
        if (box == null || !box.hasSize) continue;
        final rect = box.localToGlobal(Offset.zero) & box.size;
        if (rect.contains(globalPos)) {
          return buttons[i].id;
        }
      }
      return null;
    }

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) => controller.handleDjPointerMove(
        e.pointer,
        hitTestButtonId(e.position),
      ),
      onPointerMove: (e) => controller.handleDjPointerMove(
        e.pointer,
        hitTestButtonId(e.position),
      ),
      onPointerUp: (e) => controller.handleDjPointerEnd(e.pointer),
      onPointerCancel: (e) => controller.handleDjPointerEnd(e.pointer),
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 24),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: cols == 2 ? 1.15 : 0.98,
        ),
        itemCount: buttons.length,
        itemBuilder: (_, idx) {
          final btn = buttons[idx];
          final isPlaying = controller.activeButtonIds.contains(btn.id);
          return Column(
            children: [
              Expanded(
                child: SizedBox.expand(
                  key: keys[idx],
                  child: _buildButtonPadGraphic(
                    isPlaying: isPlaying,
                    isHighlighted: false,
                    normalAssetPath: btn.normalAssetPath,
                    activeAssetPath: btn.activeAssetPath,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              _buildSingleLineButtonTitle(
                title: btn.title,
                onDoubleTap: () => _openButtonSettings(btn),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStandardButtonsGrid() {
    final buttons = controller.currentLabel.buttons;
    final cols = controller.currentLabel.gridColumns;
    final isSelDel = controller.isSelectionDeleteMode;

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 24),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: cols == 2 ? 1.15 : 0.98,
      ),
      itemCount: buttons.length,
      itemBuilder: (_, idx) {
        final btn = buttons[idx];
        final isPlaying = controller.activeButtonIds.contains(btn.id);
        final isChecked = controller.isItemSelectedForDelete(btn.id);

        Widget buildTile({bool isHighlighted = false, bool dragging = false}) {
          return Column(
            children: [
              Expanded(
                child: Opacity(
                  opacity: dragging ? 0.85 : 1.0,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildButtonPadGraphic(
                        isPlaying: isPlaying,
                        isHighlighted: isHighlighted || (isSelDel && isChecked),
                        normalAssetPath: btn.normalAssetPath,
                        activeAssetPath: btn.activeAssetPath,
                      ),
                      if (isSelDel) _buildSelectionCheckboxBadge(isChecked),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              _buildSingleLineButtonTitle(
                title: btn.title,
                onDoubleTap: () => _openButtonSettings(btn),
              ),
            ],
          );
        }

        if (isSelDel) {
          return GestureDetector(
            onTap: () => controller.toggleSelectionForDelete(btn.id),
            child: buildTile(),
          );
        }

        return DragTarget<int>(
          onAcceptWithDetails: (details) =>
              controller.moveOrSwapButton(details.data, idx),
          builder: (_, candidateData, __) {
            return LongPressDraggable<int>(
              data: idx,
              feedback: Material(
                color: Colors.transparent,
                child: SizedBox(
                  width: 112,
                  height: 112,
                  child: buildTile(isHighlighted: true, dragging: true),
                ),
              ),
              childWhenDragging: Opacity(opacity: 0.35, child: buildTile()),
              child: GestureDetector(
                onTap: () => controller.onButtonTapped(btn),
                child: buildTile(isHighlighted: candidateData.isNotEmpty),
              ),
            );
          },
        );
      },
    );
  }
}

class _MarqueeSingleLineText extends StatefulWidget {
  final String text;
  const _MarqueeSingleLineText({required this.text});

  @override
  State<_MarqueeSingleLineText> createState() => _MarqueeSingleLineTextState();
}

class _MarqueeSingleLineTextState extends State<_MarqueeSingleLineText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  double _singleWidth = 0;
  double _containerWidth = 0;
  static const double _gap = 36.0;
  static const TextStyle _style = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this);
  }

  @override
  void didUpdateWidget(covariant _MarqueeSingleLineText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _singleWidth = 0;
    }
  }

  void _syncAnimation(double containerWidth, double textWidth) {
    final bool shouldScroll = textWidth > containerWidth + 1.0;
    if (!shouldScroll) {
      if (_animController.isAnimating) {
        _animController.stop();
        _animController.value = 0;
      }
      return;
    }
    final double loopDistance = textWidth + _gap;
    final int durationMs = max<int>(2000, (loopDistance * 28).round());
    final nextDur = Duration(milliseconds: durationMs);
    if (_animController.duration != nextDur || !_animController.isAnimating) {
      _animController.duration = nextDur;
      _animController.repeat();
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth.isFinite ? constraints.maxWidth : 100.0;
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: _style),
          maxLines: 1,
          textDirection: TextDirection.ltr,
        )..layout();
        final textW = painter.width;
        _singleWidth = textW;
        _containerWidth = maxW;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _syncAnimation(_containerWidth, _singleWidth);
          }
        });

        if (textW <= maxW + 1.0) {
          return Center(
            child: Text(
              widget.text,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              style: _style,
            ),
          );
        }

        final double loopDistance = textW + _gap;
        return ClipRect(
          child: AnimatedBuilder(
            animation: _animController,
            builder: (context, _) {
              final dx = -_animController.value * loopDistance;
              return OverflowBox(
                alignment: Alignment.centerLeft,
                minWidth: 0,
                maxWidth: double.infinity,
                child: Transform.translate(
                  offset: Offset(dx, 0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.text,
                        maxLines: 1,
                        softWrap: false,
                        style: _style,
                      ),
                      const SizedBox(width: _gap),
                      Text(
                        widget.text,
                        maxLines: 1,
                        softWrap: false,
                        style: _style,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _AlignedRangeBar extends StatefulWidget {
  final String labelText;
  final double startValue;
  final double endValue;
  final double minBound;
  final double maxBound;
  final double minGap;
  final List<double>? initialWaveformBars;
  final Future<List<double>> Function()? waveformLoader;
  final String Function(double startVal, double endVal) summaryBuilder;
  final void Function(double newStart, double newEnd, String activeThumb)
      onChanged;
  final void Function(double newStart, double newEnd, String activeThumb)?
      onChangeEnd;

  const _AlignedRangeBar({
    required this.labelText,
    required this.startValue,
    required this.endValue,
    required this.minBound,
    required this.maxBound,
    required this.minGap,
    this.initialWaveformBars,
    this.waveformLoader,
    required this.summaryBuilder,
    required this.onChanged,
    this.onChangeEnd,
  });

  @override
  State<_AlignedRangeBar> createState() => _AlignedRangeBarState();
}

class _AlignedRangeBarState extends State<_AlignedRangeBar> {
  static const double _thumbRadius = 14.0;
  List<double> _waveformBars = const [];

  @override
  void initState() {
    super.initState();
    if (widget.initialWaveformBars != null &&
        widget.initialWaveformBars!.isNotEmpty) {
      _waveformBars = widget.initialWaveformBars!;
    } else {
      _loadBars();
    }
  }

  Future<void> _loadBars() async {
    final loader = widget.waveformLoader;
    if (loader == null) return;
    final loaded = await loader();
    if (mounted && loaded.isNotEmpty) {
      setState(() => _waveformBars = loaded);
    }
  }

  double _ratioToValue(double ratio) {
    final span = max<double>(0.001, widget.maxBound - widget.minBound);
    return widget.minBound + ratio.clamp(0.0, 1.0) * span;
  }

  @override
  Widget build(BuildContext context) {
    final span = max<double>(0.001, widget.maxBound - widget.minBound);
    final safeStart = widget.startValue
        .clamp(widget.minBound, widget.maxBound - widget.minGap)
        .toDouble();
    final safeEnd = widget.endValue
        .clamp(safeStart + widget.minGap, widget.maxBound)
        .toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.labelText,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
        const SizedBox(height: 2),
        Text(
          widget.summaryBuilder(safeStart, safeEnd),
          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final fullWidth = max<double>(40.0, constraints.maxWidth);
            final trackWidth = max<double>(10.0, fullWidth - _thumbRadius * 2);
            final startRatio = (safeStart - widget.minBound) / span;
            final endRatio = (safeEnd - widget.minBound) / span;
            final startCenterX = _thumbRadius + startRatio * trackWidth;
            final endCenterX = _thumbRadius + endRatio * trackWidth;

            void handleStartDrag(double localDx) {
              final ratio = (localDx - _thumbRadius) / trackWidth;
              final raw = _ratioToValue(ratio);
              final nextStart = raw
                  .clamp(widget.minBound, safeEnd - widget.minGap)
                  .toDouble();
              widget.onChanged(nextStart, safeEnd, 'start');
            }

            void handleEndDrag(double localDx) {
              final ratio = (localDx - _thumbRadius) / trackWidth;
              final raw = _ratioToValue(ratio);
              final nextEnd = raw
                  .clamp(safeStart + widget.minGap, widget.maxBound)
                  .toDouble();
              widget.onChanged(safeStart, nextEnd, 'end');
            }

            return SizedBox(
              width: fullWidth,
              child: Column(
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) => handleStartDrag(d.localPosition.dx),
                    onHorizontalDragStart: (d) =>
                        handleStartDrag(d.localPosition.dx),
                    onHorizontalDragUpdate: (d) =>
                        handleStartDrag(d.localPosition.dx),
                    onHorizontalDragEnd: (_) =>
                        widget.onChangeEnd?.call(safeStart, safeEnd, 'start'),
                    child: SizedBox(
                      height: 30,
                      width: fullWidth,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: startCenterX - _thumbRadius,
                            top: 1,
                            child: Container(
                              width: _thumbRadius * 2,
                              height: 26,
                              decoration: BoxDecoration(
                                color: const Color(0xFF00F0FF),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF00F0FF)
                                        .withOpacity(0.45),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.arrow_downward_rounded,
                                size: 17,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 36,
                    width: fullWidth,
                    child: Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        Positioned(
                          left: _thumbRadius,
                          right: _thumbRadius,
                          top: 0,
                          bottom: 0,
                          child: CustomPaint(
                            painter: _WaveformTrackPainter(
                              bars: _waveformBars,
                              startRatio: startRatio.clamp(0.0, 1.0),
                              endRatio: endRatio.clamp(0.0, 1.0),
                            ),
                          ),
                        ),
                        Positioned(
                          left: startCenterX - 1.0,
                          top: 0,
                          bottom: 0,
                          child: Container(
                            width: 2.0,
                            color: const Color(0xFF00F0FF),
                          ),
                        ),
                        Positioned(
                          left: endCenterX - 1.0,
                          top: 0,
                          bottom: 0,
                          child: Container(
                            width: 2.0,
                            color: const Color(0xFFFF2A85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) => handleEndDrag(d.localPosition.dx),
                    onHorizontalDragStart: (d) =>
                        handleEndDrag(d.localPosition.dx),
                    onHorizontalDragUpdate: (d) =>
                        handleEndDrag(d.localPosition.dx),
                    onHorizontalDragEnd: (_) =>
                        widget.onChangeEnd?.call(safeStart, safeEnd, 'end'),
                    child: SizedBox(
                      height: 30,
                      width: fullWidth,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: endCenterX - _thumbRadius,
                            top: 3,
                            child: Container(
                              width: _thumbRadius * 2,
                              height: 26,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF2A85),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFF2A85)
                                        .withOpacity(0.45),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.arrow_upward_rounded,
                                size: 17,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _WaveformTrackPainter extends CustomPainter {
  final List<double> bars;
  final double startRatio;
  final double endRatio;

  const _WaveformTrackPainter({
    required this.bars,
    required this.startRatio,
    required this.endRatio,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bgRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(6),
    );
    final bgPaint = Paint()..color = Colors.white.withOpacity(0.08);
    canvas.drawRRect(bgRect, bgPaint);

    final selLeft = (startRatio * size.width).clamp(0.0, size.width);
    final selRight = (endRatio * size.width).clamp(selLeft, size.width);
    if (selRight > selLeft) {
      final selRect = Rect.fromLTRB(selLeft, 0, selRight, size.height);
      final selBgPaint = Paint()
        ..color = const Color(0xFF00F0FF).withOpacity(0.14);
      canvas.drawRect(selRect, selBgPaint);
    }

    // Center baseline
    final centerY = size.height / 2;
    final baselinePaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(0, centerY),
      Offset(size.width, centerY),
      baselinePaint,
    );

    final effectiveBars = bars.isNotEmpty
        ? bars
        : List<double>.generate(
            48,
            (i) => (i % 7 == 0) ? 0.04 : (0.25 + 0.55 * sin(i * 0.7).abs()),
          );

    final count = effectiveBars.length;
    final slotW = size.width / count;
    final barW = max<double>(1.5, slotW * 0.62);

    final activeSoundPaint = Paint()
      ..color = const Color(0xFF00F0FF)
      ..style = PaintingStyle.fill;
    final inactiveSoundPaint = Paint()
      ..color = Colors.white38
      ..style = PaintingStyle.fill;
    final silentPaint = Paint()
      ..color = Colors.white12
      ..style = PaintingStyle.fill;

    for (int i = 0; i < count; i++) {
      final ratio = (i + 0.5) / count;
      final inRange = ratio >= startRatio && ratio <= endRatio;
      final amp = effectiveBars[i].clamp(0.02, 1.0);
      final isSilent = amp <= 0.06;
      final barH = isSilent
          ? 2.0
          : max<double>(4.0, amp * (size.height - 6.0));
      final cx = (i + 0.5) * slotW;
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, centerY),
          width: barW,
          height: barH,
        ),
        const Radius.circular(1.5),
      );
      final paint = isSilent
          ? silentPaint
          : (inRange ? activeSoundPaint : inactiveSoundPaint);
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformTrackPainter oldDelegate) {
    return oldDelegate.startRatio != startRatio ||
        oldDelegate.endRatio != endRatio ||
        oldDelegate.bars != bars;
  }
}
