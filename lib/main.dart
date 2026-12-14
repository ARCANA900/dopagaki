import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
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
class _AppI18n {
  final String code;
  const _AppI18n(this.code);

  bool get isEn => code == 'en';
  bool get isZhCn => code == 'zh_CN';
  bool get isZhTw => code == 'zh_TW';
  bool get isZh => isZhCn || isZhTw;
  bool get isJa => code == 'ja';

  String pick({
    required String ja,
    required String en,
    required String zhCn,
    required String zhTw,
  }) {
    if (isEn) return en;
    if (isZhCn) return zhCn;
    if (isZhTw) return zhTw;
    return ja;
  }

  String get appTitle => pick(
        ja: 'ドパガキミュージアム',
        en: 'Dopagaki Museum',
        zhCn: '多巴胺博物馆',
        zhTw: '多巴胺博物館',
      );

  String get closeLabel => pick(
        ja: '閉じる',
        en: 'Close',
        zhCn: '关闭',
        zhTw: '關閉',
      );

  String get cancelLabel => pick(
        ja: 'キャンセル',
        en: 'Cancel',
        zhCn: '取消',
        zhTw: '取消',
      );

  String get confirmLabel => pick(
        ja: '確認',
        en: 'Confirm',
        zhCn: '确认',
        zhTw: '確認',
      );

  String get saveLabel => pick(
        ja: '保存',
        en: 'Save',
        zhCn: '保存',
        zhTw: '儲存',
      );

  String get saveActionLabel => pick(
        ja: '保存する',
        en: 'Save',
        zhCn: '保存',
        zhTw: '儲存',
      );

  String get backLabel => pick(
        ja: '戻る',
        en: 'Back',
        zhCn: '返回',
        zhTw: '返回',
      );

  String get nextLabel => pick(
        ja: '次へ',
        en: 'Next',
        zhCn: '下一步',
        zhTw: '下一步',
      );

  String get proceedLabel => pick(
        ja: '進む',
        en: 'Next',
        zhCn: '继续',
        zhTw: '繼續',
      );

  String get doneCloseLabel => pick(
        ja: '完了（閉じる）',
        en: 'Done (Close)',
        zhCn: '完成（关闭）',
        zhTw: '完成（關閉）',
      );

  String get imagePreparingLabel => pick(
        ja: '画像準備中',
        en: 'Image coming soon',
        zhCn: '图片准备中',
        zhTw: '圖片準備中',
      );

  String get mustReadButtonLabel => pick(
        ja: '必読お願いします!!',
        en: 'Must Read!!',
        zhCn: '必读说明!!',
        zhTw: '必讀說明!!',
      );

  String get howToPlayListTitle => pick(
        ja: '遊び方一覧（その1〜その11）',
        en: 'How to Play (Parts 1–11)',
        zhCn: '玩法说明一览（第1～11项）',
        zhTw: '玩法說明一覽（第1～11項）',
      );

  String get howToPlay11Title => pick(
        ja: '遊び方一覧（11項目）',
        en: 'How to Play (11 Topics)',
        zhCn: '玩法说明一览（11项）',
        zhTw: '玩法說明一覽（11項）',
      );

  String get backToTitleLabel => pick(
        ja: 'タイトルに戻る',
        en: 'Back to Title',
        zhCn: '返回标题',
        zhTw: '返回標題',
      );

  String get backToListLabel => pick(
        ja: '一覧に戻る',
        en: 'Back to List',
        zhCn: '返回列表',
        zhTw: '返回列表',
      );

  String get viewGuideDetailLabel => pick(
        ja: '遊び方を詳しく',
        en: 'Detailed Guide',
        zhCn: '查看详细玩法',
        zhTw: '查看詳細玩法',
      );

  String viewGuideImagesLabel(int count) => pick(
        ja: '説明画像を見る（$count枚）',
        en: 'View Guide Images ($count)',
        zhCn: '查看说明图片（$count张）',
        zhTw: '查看說明圖片（$count張）',
      );

  String get guideImagesPreparingLabel => pick(
        ja: '説明画像（画像準備中）',
        en: 'Guide Images (Coming soon)',
        zhCn: '说明图片（准备中）',
        zhTw: '說明圖片（準備中）',
      );

  String get precautionImageLoadError => pick(
        ja: '注意事項画像を読み込めませんでした',
        en: 'Could not load precaution image',
        zhCn: '无法加载注意事项图片',
        zhTw: '無法載入注意事項圖片',
      );

  String get checkWithImagesLabel => pick(
        ja: '画像でも確認（2枚）',
        en: 'View Images (2)',
        zhCn: '看图确认（2张）',
        zhTw: '看圖確認（2張）',
      );

  String get precautionsModalTitle => pick(
        ja: '必読：お金とご利用に関する大切な注意事項',
        en: 'Must Read: Important Notes on Purchases & Usage',
        zhCn: '必读：关于付费与使用的注意事项',
        zhTw: '必讀：關於付費與使用的注意事項',
      );

  String get adFirstRecommendationTitle => pick(
        ja: 'まずは広告のみで遊ぶことをお勧めします',
        en: 'We recommend trying with ads first',
        zhCn: '建议先仅通过广告体验',
        zhTw: '建議先僅透過廣告體驗',
      );

  String get adFirstRecommendationBody => pick(
        ja: '本アプリは課金をしなくても、広告視聴によってボタン枠の追加や新しいタブの追加を行い、十分に遊ぶことができます。\nまずは広告機能で操作感や楽しみ方をお試しください。',
        en: 'You can enjoy the app thoroughly without paying by watching ads to unlock extra button slots and new tabs.\nTry the controls and gameplay with ads first.',
        zhCn: '无需付费，通过观看广告即可增加按键槽位和新增标签页，充分体验本应用。\n建议先通过广告功能熟悉操作与玩法。',
        zhTw: '無需付費，透過觀看廣告即可增加按鍵槽位與新增分頁，充分體驗本應用程式。\n建議先透過廣告功能熟悉操作與玩法。',
      );

  List<(String, String)> get precautionSections => [
        (
          pick(
            ja: '1. 誤タップ返金（48時間以内）について',
            en: '1. Accidental Tap Refunds (Within 48 Hours)',
            zhCn: '1. 误触退款（48小时内）',
            zhTw: '1. 誤觸退款（48小時內）',
          ),
          pick(
            ja: 'Google Play の規定により、誤操作や意図しない購入の場合、購入から48時間以内であれば Google Play ストアの注文履歴・ヘルプからユーザー様ご自身で返金リクエストが可能です。\n48時間を超えると自動返金の対象外となる場合があります。購入前の確認画面を必ずご確認ください。',
            en: 'Under Google Play policies, you can request a refund directly from your Google Play order history/help within 48 hours of an accidental or unintended purchase.\nRequests after 48 hours may not qualify. Please review the confirmation dialog before purchasing.',
            zhCn: '根据 Google Play 规则，如因误操作或非本意购买，在购买后48小时内可在 Google Play 商店的订单历史记录或帮助中自行申请退款。\n超过48小时可能无法退款，购买前请务必确认提示信息。',
            zhTw: '依 Google Play 規範，如因誤操作或非本意購買，在購買後48小時內可於 Google Play 商店的訂單紀錄或說明中自行申請退款。\n超過48小時可能無法退款，購買前請務必確認提示資訊。',
          ),
        ),
        (
          pick(
            ja: '2. タブ購入はモード・タブごとに個別です',
            en: '2. Tab Purchases Are Separate per Mode & Tab',
            zhCn: '2. 标签页购买按模式与标签页独立计算',
            zhTw: '2. 分頁購買依模式與分頁獨立計算',
          ),
          pick(
            ja: '本アプリは「通常系モード（単発・同時・タイマー）」「DJモード」「リバイバルモード」でタブが完全に分かれています。\n・別モード・別タブへの枠や購入の引き継ぎはありません。\n・枠拡張やタブ追加は各モード・タブごとに個別購入（または広告視聴）が必要となります。',
            en: 'Tabs are completely separate across Standard modes (Single / Multi / Timer), DJ Mode, and Revival Mode.\n• Slots and purchases do not carry over to other modes or tabs.\n• Slot expansions and new tabs require separate purchases (or ad views) per mode/tab.',
            zhCn: '本应用的标签页在“普通模式（单曲/同时/定时器）”、“DJ模式”、“回忆模式”之间完全独立。\n• 槽位与购买不会跨模式或跨标签页继承。\n• 槽位扩容与新增标签页需按各模式和标签页分别购买（或观看广告）。',
            zhTw: '本應用程式的分頁在「一般模式（單曲/同時/計時器）」、「DJ模式」、「回憶模式」之間完全獨立。\n• 槽位與購買不會跨模式或跨分頁繼承。\n• 槽位擴充與新增分頁需依各模式與分頁分別購買（或觀看廣告）。',
          ),
        ),
        (
          pick(
            ja: '3. アカウント登録不要（Googleアカウント前提）',
            en: '3. No Separate Account Needed (Google Account)',
            zhCn: '3. 无需单独注册账号（基于 Google 账号）',
            zhTw: '3. 無需另外註冊帳號（基於 Google 帳號）',
          ),
          pick(
            ja: 'アプリ独自の会員登録やログインは一切不要です。\nGoogle Play アカウントを通じて安全に課金や購入管理が行われますので、アプリ起動後すぐにご利用いただけます。',
            en: 'No separate app registration or login is required.\nPurchases are managed securely through your Google Play account so you can start right away.',
            zhCn: '无需注册应用专属账号或登录。\n付费与购买记录通过您的 Google Play 账号安全管理，启动后即可立即使用。',
            zhTw: '無需註冊應用程式專屬帳號或登入。\n付費與購買紀錄透過您的 Google Play 帳號安全管理，啟動後即可立即使用。',
          ),
        ),
        (
          pick(
            ja: '4. 再DL・機種変時の購入履歴とローカルデータ',
            en: '4. Reinstalls / Device Changes: Purchases vs. Local Data',
            zhCn: '4. 重新下载/更换设备时的购买记录与本地数据',
            zhTw: '4. 重新下載/更換裝置時的購買紀錄與本機資料',
          ),
          pick(
            ja: 'ストアでの購入履歴は同じ Google アカウントで復元可能です。\n※ただし端末内に保存された録音クリップやボタン配置などのローカルデータは、アプリの再インストールや機種変更時に自動復元されません。',
            en: 'Store purchases can be restored with the same Google account.\n* However, local data such as recorded clips and button layouts saved on the device is not automatically restored upon reinstall or device change.',
            zhCn: '使用同一 Google 账号可恢复商店购买记录。\n※ 但保存在设备本地的录音剪辑与按键布局等数据，在重新安装或更换设备时不会自动恢复。',
            zhTw: '使用同一 Google 帳號可還原商店購買紀錄。\n※ 但保存在裝置本機的錄音剪輯與按鍵配置等資料，在重新安裝或更換裝置時不會自動還原。',
          ),
        ),
        (
          pick(
            ja: '5. 大音量再生にご注意',
            en: '5. High Volume Caution',
            zhCn: '5. 注意高音量播放',
            zhTw: '5. 注意高音量播放',
          ),
          pick(
            ja: '端末のメディア音量設定や登録した音源ファイルの音量レベルにより、突然大音量で音声が流れる可能性があります。\nイヤホン使用時や周囲の環境に合わせ、事前に端末の音量を下げてご確認ください。',
            en: 'Depending on media volume settings and audio file levels, loud sound may play suddenly.\nLower your device volume beforehand, especially when using earphones or in quiet surroundings.',
            zhCn: '根据设备媒体音量设置和导入音频的音量电平，可能会突然播放较大音量。\n使用耳机或身处安静环境时，请提前调低设备音量确认。',
            zhTw: '依裝置媒體音量設定與匯入音訊的音量電平，可能會突然播放較大音量。\n使用耳機或身處安靜環境時，請提前調低裝置音量確認。',
          ),
        ),
      ];

  String get shopTitle => pick(
        ja: '着せ替え SHOP（猫ボタンタップで試聴）',
        en: 'Costume SHOP (Tap cat button to preview)',
        zhCn: '装扮商店（点击猫咪按钮试听）',
        zhTw: '裝扮商店（點擊貓咪按鈕試聽）',
      );
  String get shopVoiceSection => pick(
        ja: 'VOICE（起動GIF: active_cat）',
        en: 'VOICE (Active GIF: active_cat)',
        zhCn: '语音（播放动画: active_cat）',
        zhTw: '語音（播放動畫: active_cat）',
      );
  String get shopSongSection => pick(
        ja: 'SONG（起動GIF: active_cat2）',
        en: 'SONG (Active GIF: active_cat2)',
        zhCn: '歌曲（播放动画: active_cat2）',
        zhTw: '歌曲（播放動畫: active_cat2）',
      );
  String get purchaseConfirmTitle => pick(
        ja: '購入確認',
        en: 'Confirm Purchase',
        zhCn: '购买确认',
        zhTw: '購買確認',
      );
  String get purchaseButtonLabel => pick(
        ja: '購入する',
        en: 'Buy',
        zhCn: '购买',
        zhTw: '購買',
      );
  String get ownedBadgeLabel => pick(
        ja: '所持済',
        en: 'Owned',
        zhCn: '已拥有',
        zhTw: '已擁有',
      );
  String get purchasedBadgeLabel => pick(
        ja: '購入済',
        en: 'Purchased',
        zhCn: '已购买',
        zhTw: '已購買',
      );
  String get unpurchasedBadgeLabel => pick(
        ja: '未購入',
        en: 'Not owned',
        zhCn: '未购买',
        zhTw: '未購買',
      );
  String remainingPreviewLabel(int remain) => pick(
        ja: '残$remain/3回',
        en: '$remain/3 left',
        zhCn: '剩$remain/3次',
        zhTw: '剩$remain/3次',
      );

  String modeLabel(PlayMode mode) {
    switch (mode) {
      case PlayMode.single:
        return pick(ja: '単発切替', en: 'Single', zhCn: '单曲切换', zhTw: '單曲切換');
      case PlayMode.multi:
        return pick(ja: '同時(5)', en: 'Multi (5)', zhCn: '同时(5)', zhTw: '同時(5)');
      case PlayMode.autoTimer:
        return pick(ja: '自動タイマー', en: 'Auto Timer', zhCn: '自动定时器', zhTw: '自動計時器');
      case PlayMode.dj:
        return pick(ja: 'DJモード', en: 'DJ Mode', zhCn: 'DJ模式', zhTw: 'DJ模式');
      case PlayMode.revival:
        return pick(ja: 'リバイバル', en: 'Revival', zhCn: '回忆模式', zhTw: '回憶模式');
      case PlayMode.concert:
        return pick(ja: 'コンサート', en: 'Concert', zhCn: '演唱会', zhTw: '演唱會');
    }
  }

  String modeDescription(PlayMode mode) {
    switch (mode) {
      case PlayMode.single:
        return pick(
          ja: 'ボタンをタップすると、現在再生中の音を自動で停止し、新しくタップした音だけを単独で再生します。',
          en: 'Tapping a button automatically stops any currently playing sound and plays only the newly tapped sound.',
          zhCn: '点击按钮时会自动停止当前正在播放的声音，仅单独播放新点击的声音。',
          zhTw: '點擊按鈕時會自動停止目前正在播放的聲音，僅單獨播放新點擊的聲音。',
        );
      case PlayMode.multi:
        return pick(
          ja: '最大5つまでの音声を同時に重ねて再生できます。複数のSEやボイスを組み合わせて鳴らしたい時に最適です。',
          en: 'Layer up to 5 sounds simultaneously. Great for combining multiple sound effects or voices.',
          zhCn: '最多可同时叠加播放5个音频，适合组合多个音效或语音一起播放。',
          zhTw: '最多可同時疊加播放5個音訊，適合組合多個音效或語音一起播放。',
        );
      case PlayMode.autoTimer:
        return pick(
          ja: '設定した間隔（3秒〜120秒）ごとに自動再生を行います。右のボタンで「ランダム」「巡回」「1曲リピート」を切り替えられます（長押しで説明）。',
          en: 'Auto-plays at your chosen interval (3s–120s). Use the button on the right to switch Random, Sequential, or Single Repeat (long-press for details).',
          zhCn: '按设定的间隔（3秒～120秒）自动播放。右侧按钮可切换“随机”、“顺序”、“单曲循环”（长按查看说明）。',
          zhTw: '依設定的間隔（3秒～120秒）自動播放。右側按鈕可切換「隨機」、「順序」、「單曲循環」（長按查看說明）。',
        );
      case PlayMode.dj:
        return pick(
          ja: '押している間だけ鳴るホールド再生と、タッチ後に指定時間ぶん独立して重ね再生できるDJボタンで演奏できるモードです。',
          en: 'Play with Hold buttons that sound while pressed and DJ buttons that layer independently for a set duration on touch.',
          zhCn: '可使用按住时发声的保持播放，以及触摸后按设定时间独立叠加播放的DJ按键进行演奏。',
          zhTw: '可使用按住時發聲的保持播放，以及觸摸後依設定時間獨立疊加播放的DJ按鍵進行演奏。',
        );
      case PlayMode.revival:
        return pick(
          ja: 'アプリ内で録音（再生履歴・区間記録）して切り抜いた音声を展示・再生する特別モードです。',
          en: 'A special mode to showcase and play back audio clips recorded and trimmed inside the app.',
          zhCn: '用于展示与播放应用内录音剪辑片段的特别模式。',
          zhTw: '用於展示與播放應用程式內錄音剪輯片段的特別模式。',
        );
      case PlayMode.concert:
        return pick(
          ja: 'コンサートモードです（𝙲𝚘𝚖𝚒𝚗𝚐 𝚜𝚘𝚘𝚗...）。',
          en: 'Concert Mode (Coming soon...).',
          zhCn: '演唱会模式（敬请期待...）。',
          zhTw: '演唱會模式（敬請期待...）。',
        );
    }
  }

  String autoTimerPatternLabel(AutoTimerPattern pattern) {
    switch (pattern) {
      case AutoTimerPattern.random:
        return pick(ja: 'ランダム', en: 'Random', zhCn: '随机', zhTw: '隨機');
      case AutoTimerPattern.sequential:
        return pick(ja: '巡回', en: 'Sequential', zhCn: '顺序', zhTw: '順序');
      case AutoTimerPattern.singleRepeat:
        return pick(ja: '1曲リピート', en: 'Single Repeat', zhCn: '单曲循环', zhTw: '單曲循環');
    }
  }

  String autoTimerPatternDescription(AutoTimerPattern pattern) {
    switch (pattern) {
      case AutoTimerPattern.random:
        return pick(
          ja: 'ランダム：現在のタブ内のボタンからランダムで自動再生します。2度続けて同じボタンにならないように選びます。',
          en: 'Random: Auto-plays buttons at random in the current tab while avoiding repeating the same button twice in a row.',
          zhCn: '随机：在当前标签页的按钮中随机自动播放，尽量避免连续两次选中同一按钮。',
          zhTw: '隨機：在目前分頁的按鈕中隨機自動播放，盡量避免連續兩次選中同一按鈕。',
        );
      case AutoTimerPattern.sequential:
        return pick(
          ja: '巡回：現在のタブ内のボタンを順番に再生し、最後までいったら先頭へ戻ります。',
          en: 'Sequential: Plays buttons in order in the current tab and loops back to the start after the last one.',
          zhCn: '顺序：按顺序播放当前标签页的按钮，到达末尾后返回开头。',
          zhTw: '順序：依序播放目前分頁的按鈕，到達結尾後返回開頭。',
        );
      case AutoTimerPattern.singleRepeat:
        return pick(
          ja: '1曲リピート：直前に押した（または選んだ）1つのボタンを繰り返し自動再生します。',
          en: 'Single Repeat: Repeatedly auto-plays the single button you pressed or selected most recently.',
          zhCn: '单曲循环：重复自动播放刚刚按下的（或选定的）单个按钮。',
          zhTw: '單曲循環：重複自動播放剛剛按下的（或選定的）單一按鈕。',
        );
    }
  }

  String get autoTimerSwitchNote => pick(
        ja: '※ 切り替えを押すと再生中の音は止まり、そのあと押したボタンから適用されます。',
        en: '* Switching stops current playback and applies from the next button you tap.',
        zhCn: '※ 切换时会停止当前播放的声音，之后从点击的按钮开始生效。',
        zhTw: '※ 切換時會停止目前播放的聲音，之後從點擊的按鈕開始生效。',
      );

  String get selectionDeleteConfirmTitle => pick(
        ja: '選択削除の確認',
        en: 'Confirm Selection Delete',
        zhCn: '确认批量删除',
        zhTw: '確認批次刪除',
      );
  String get abortSelectionDeleteMessage => pick(
        ja: '選択削除を中止しますか？',
        en: 'Cancel selection delete mode?',
        zhCn: '要中止选择删除吗？',
        zhTw: '要中止選擇刪除嗎？',
      );
  String confirmDeleteCountMessage(int count) => pick(
        ja: '選択した $count 件を削除しますか？',
        en: 'Delete $count selected item(s)?',
        zhCn: '要删除选中的 $count 项吗？',
        zhTw: '要刪除選取的 $count 項嗎？',
      );
  String deletedCountToast(int count) => pick(
        ja: '$count件削除しました',
        en: 'Deleted $count item(s)',
        zhCn: '已删除 $count 项',
        zhTw: '已刪除 $count 項',
      );
  String get inSelectionDeleteToast => pick(
        ja: '選択削除中です。',
        en: 'In selection delete mode.',
        zhCn: '正在进行选择删除。',
        zhTw: '正在進行選擇刪除。',
      );
  String get savedToast => pick(ja: '保存しました', en: 'Saved', zhCn: '已保存', zhTw: '已儲存');
  String get alreadySavedToast => pick(ja: '保存済みです', en: 'Already saved', zhCn: '已保存', zhTw: '已儲存');
  String get deletedToast => pick(ja: '削除しました', en: 'Deleted', zhCn: '已删除', zhTw: '已刪除');
  String get startRecordingToast => pick(ja: '録音を開始します', en: 'Recording started', zhCn: '开始录音', zhTw: '開始錄音');
  String get stopRecordingToast => pick(ja: '録音を終了します', en: 'Recording stopped', zhCn: '结束录音', zhTw: '結束錄音');

  String get renameTabTitle => pick(ja: 'タブ名を変更', en: 'Rename Tab', zhCn: '重命名标签页', zhTw: '重新命名分頁');
  String get renameTabHint => pick(
        ja: '例: #ねこ# や いや#ねこ#し',
        en: 'e.g. #cat# or My Tab #cat#',
        zhCn: '例：#猫咪# 或 我的展厅#猫咪#',
        zhTw: '例：#貓咪# 或 我的展廳#貓咪#',
      );
  String get renameTabHelper => pick(
        ja: '※ #...# で囲んだ文字は表示から消えます。\n※ #ねこ# を含めると背景が猫背景に変わります。',
        en: '* Text inside #...# is hidden from display.\n* Including #cat# switches to the cat background.',
        zhCn: '※ #...# 包裹的文字不会显示在名称中。\n※ 包含 #猫咪# 时背景会切换为猫咪背景。',
        zhTw: '※ #...# 包裹的文字不會顯示在名稱中。\n※ 包含 #貓咪# 時背景會切換為貓咪背景。',
      );
  String get changeLabel => pick(ja: '変更', en: 'Update', zhCn: '修改', zhTw: '修改');
  String get deleteActionLabel => pick(ja: '削除する', en: 'Delete', zhCn: '删除', zhTw: '刪除');

  String get notEnoughSlotsTitle => pick(
        ja: '手元のボタン枠が足りません',
        en: 'Not enough button slots',
        zhCn: '当前按键槽位不足',
        zhTw: '目前按鍵槽位不足',
      );
  String get notEnoughSlotsBody => pick(
        ja: '30秒広告を見るとボタン枠が2個追加されます。\n購入するとこのタブが上限20個まで拡張されます。',
        en: 'Watch a 30s ad to add 2 button slots.\nPurchasing expands this tab up to the max of 20 slots.',
        zhCn: '观看30秒广告可增加2个按键槽位。\n购买可将此标签页扩展至上限20个。',
        zhTw: '觀看30秒廣告可增加2個按鍵槽位。\n購買可將此分頁擴充至上限20個。',
      );
  String get adPlus2Label => pick(ja: '30秒広告（+2個）', en: '30s Ad (+2)', zhCn: '30秒广告（+2个）', zhTw: '30秒廣告（+2個）');
  String get buyMax20Label => pick(ja: '購入（満20個）', en: 'Buy (Max 20)', zhCn: '购买（满20个）', zhTw: '購買（滿20個）');
  String get mockAdTitle => pick(ja: '広告再生中（モック）', en: 'Playing Ad (Mock)', zhCn: '广告播放中（模拟）', zhTw: '廣告播放中（模擬）');
  String mockAdBody(int secLeft) => pick(
        ja: '残り $secLeft 秒...\n（※広告SDK連携時に差し替え可能な処理です）',
        en: '$secLeft sec remaining...\n(* Placeholder replaced when ad SDK is connected)',
        zhCn: '剩余 $secLeft 秒...\n（※ 接入广告SDK时可替换为正式逻辑）',
        zhTw: '剩餘 $secLeft 秒...\n（※ 介接廣告SDK時可替換為正式邏輯）',
      );

  String newTabDialogTitle({required bool isRevival, required bool isDj}) {
    if (isRevival) {
      return pick(
        ja: 'リバイバルタブを購入（最大12個）',
        en: 'Buy Revival Tab (Max 12)',
        zhCn: '购买回忆标签页（最多12个）',
        zhTw: '購買回憶分頁（最多12個）',
      );
    }
    if (isDj) {
      return pick(ja: 'DJ専用タブを追加', en: 'Add DJ Tab', zhCn: '添加DJ专用标签页', zhTw: '新增DJ專用分頁');
    }
    return pick(ja: '新しいタブを追加', en: 'Add New Tab', zhCn: '添加新标签页', zhTw: '新增分頁');
  }

  String newTabHint({required bool isRevival, required bool isDj, required int nextRevIdx}) {
    if (isRevival) {
      return pick(
        ja: '例: リバイバル$nextRevIdx',
        en: 'e.g. Revival $nextRevIdx',
        zhCn: '例：回忆$nextRevIdx',
        zhTw: '例：回憶$nextRevIdx',
      );
    }
    if (isDj) {
      return pick(ja: '例: 鍵盤セットA', en: 'e.g. Deck Set A', zhCn: '例：音轨组A', zhTw: '例：音軌組A');
    }
    return pick(ja: '例: #ねこ# や ボス戦', en: 'e.g. #cat# or Boss Stage', zhCn: '例：#猫咪# 或 Boss战', zhTw: '例：#貓咪# 或 Boss戰');
  }

  String get addByAd4Label => pick(
        ja: '広告で追加（4個所持）',
        en: 'Add via Ad (4 slots)',
        zhCn: '看广告添加（4槽位）',
        zhTw: '看廣告新增（4槽位）',
      );
  String buyNewTabLabel(bool isRevival) => isRevival
      ? pick(ja: '購入して追加', en: 'Buy & Add', zhCn: '购买并添加', zhTw: '購買並新增')
      : pick(ja: '購入で追加（満20個）', en: 'Buy & Add (Max 20)', zhCn: '购买添加（满20槽位）', zhTw: '購買新增（滿20槽位）');

  String get selectCostumeTitle => pick(
        ja: '着せ替えボタンの選択',
        en: 'Select Costume Button',
        zhCn: '选择装扮按键',
        zhTw: '選擇裝扮按鍵',
      );
  String get doubleTapToSelectHint => pick(
        ja: '（※）ダブルタップで選択できます。',
        en: '(*) Double-tap to select.',
        zhCn: '（※）双击即可选择。',
        zhTw: '（※）連點兩下即可選取。',
      );
  String get ownedOnlyLabel => pick(
        ja: '購入済みのみ表示',
        en: 'Owned only',
        zhCn: '仅显示已购买',
        zhTw: '僅顯示已購買',
      );
  String get noOwnedButtonsLabel => pick(
        ja: '購入済みのボタンがありません',
        en: 'No purchased buttons',
        zhCn: '没有已购买的按键',
        zhTw: '沒有已購買的按鍵',
      );

  String get timedPlaybackTitle => pick(
        ja: '指定時間再生',
        en: 'Timed Playback',
        zhCn: '指定时长播放',
        zhTw: '指定時長播放',
      );
  String djTimedToggleSubtitle(bool isTimed) => isTimed
      ? pick(
          ja: 'ON: タッチで指定時間再生（既定値）',
          en: 'ON: Play for set duration on touch (default)',
          zhCn: '开启：触摸后按指定时长播放（默认）',
          zhTw: '開啟：觸摸後依指定時長播放（預設）',
        )
      : pick(
          ja: 'OFF: 押している間（長押し）再生',
          en: 'OFF: Play while holding',
          zhCn: '关闭：按住时播放',
          zhTw: '關閉：按住時播放',
        );

  String volumeLabel(int pct) => pick(
        ja: '音量: $pct%',
        en: 'Volume: $pct%',
        zhCn: '音量：$pct%',
        zhTw: '音量：$pct%',
      );

  String get deleteButtonDialogTitle => pick(
        ja: 'ボタンの削除',
        en: 'Delete Button',
        zhCn: '删除按键',
        zhTw: '刪除按鍵',
      );
  String confirmDeleteNamedMessage(String name) => pick(
        ja: '「$name」を削除しますか？',
        en: 'Delete "$name"?',
        zhCn: '要删除“$name”吗？',
        zhTw: '要刪除「$name」嗎？',
      );
  String get deleteThisButtonLabel => pick(
        ja: 'このボタンを削除',
        en: 'Delete this button',
        zhCn: '删除此按键',
        zhTw: '刪除此按鍵',
      );

  String get chooseRegisterMethodTitle => pick(
        ja: 'ボタンの登録方法を選択',
        en: 'Choose Button Source',
        zhCn: '选择添加按键方式',
        zhTw: '選擇新增按鍵方式',
      );
  String get chooseRegisterMethodBody => pick(
        ja: '端末の音声ファイルを選ぶか、SHOPで購入済みの着せ替えボタンから選択してください。',
        en: 'Pick an audio file from your device or choose a purchased costume button.',
        zhCn: '请选择设备中的音频文件，或选择已购买的装扮按键。',
        zhTw: '請選擇裝置中的音訊檔案，或選擇已購買的裝扮按鍵。',
      );
  String get fromDeviceLabel => pick(
        ja: '端末のファイルから選ぶ',
        en: 'From Device',
        zhCn: '从设备选择',
        zhTw: '從裝置選取',
      );
  String get fromCostumeLabel => pick(
        ja: '着せ替えから選ぶ',
        en: 'From Costumes',
        zhCn: '从装扮选择',
        zhTw: '從裝扮選取',
      );

  String costumeVolumeDialogTitle(String title) => pick(
        ja: '$title の音量設定',
        en: '$title Volume',
        zhCn: '$title 音量设置',
        zhTw: '$title 音量設定',
      );
  String get placeButtonDialogTitle => pick(
        ja: 'ボタンを配置',
        en: 'Place Button',
        zhCn: '添加按键',
        zhTw: '新增按鍵',
      );
  String buttonSettingsDialogTitle(String title) => pick(
        ja: '$title の設定',
        en: '$title Settings',
        zhCn: '$title 设置',
        zhTw: '$title 設定',
      );
  String get buttonNameFieldLabel => pick(
        ja: 'ボタン名',
        en: 'Button Name',
        zhCn: '按键名称',
        zhTw: '按鍵名稱',
      );
  String get djTimedOnDesc => pick(
        ja: 'ON: タッチ後に指定時間ぶん独立再生',
        en: 'ON: Independent playback for set duration on touch',
        zhCn: '开启：触摸后按指定时长独立播放',
        zhTw: '開啟：觸摸後依指定時長獨立播放',
      );
  String get djTimedOffDesc => pick(
        ja: 'OFF: 押している間（ホールド）再生',
        en: 'OFF: Play while holding',
        zhCn: '关闭：按住时播放',
        zhTw: '關閉：按住時播放',
      );
  String touchDurationLabel(String cur, String maxSec) => pick(
        ja: 'タッチ後再生時間: ${cur}秒（最大 ${maxSec}秒）',
        en: 'Touch duration: ${cur}s (Max ${maxSec}s)',
        zhCn: '触摸播放时长：${cur}秒（最大 ${maxSec}秒）',
        zhTw: '觸摸播放時長：${cur}秒（最大 ${maxSec}秒）',
      );
  String fixedCostumeRangeLabel(String startSec, String endSec) => pick(
        ja: '着せ替え固定区間: 開始 ${startSec}秒 〜 終了 ${endSec}秒（変更不可）',
        en: 'Fixed costume range: ${startSec}s – ${endSec}s (Locked)',
        zhCn: '装扮固定区间：开始 ${startSec}秒 ～ 结束 ${endSec}秒（不可修改）',
        zhTw: '裝扮固定區間：開始 ${startSec}秒 ～ 結束 ${endSec}秒（無法修改）',
      );
  String playRangeLabel(String maxSec) => pick(
        ja: '再生区間（ファイル尺: ${maxSec}秒）',
        en: 'Playback Range (Length: ${maxSec}s)',
        zhCn: '播放区间（音频时长：${maxSec}秒）',
        zhTw: '播放區間（音訊長度：${maxSec}秒）',
      );
  String startEndSecLabel(String s, String e) => pick(
        ja: '開始: ${s}秒  〜  終了: ${e}秒',
        en: 'Start: ${s}s  –  End: ${e}s',
        zhCn: '开始：${s}秒  ～  结束：${e}秒',
        zhTw: '開始：${s}秒  ～  結束：${e}秒',
      );
  String get dopagakiRandomTitle => pick(
        ja: 'ドパガキ機能（ランダム再生）',
        en: 'Dopagaki Mode (Random Start)',
        zhCn: '多巴胺随机播放',
        zhTw: '多巴胺隨機播放',
      );
  String get dopagakiRandomOn => pick(
        ja: 'ON: 開始位置〜終了位置の間でランダム再生',
        en: 'ON: Random start within start–end range',
        zhCn: '开启：在开始～结束区间内随机起点播放',
        zhTw: '開啟：在開始～結束區間內隨機起點播放',
      );
  String get dopagakiRandomOff => pick(
        ja: 'OFF: 開始位置から終了位置まで再生',
        en: 'OFF: Play from start to end',
        zhCn: '关闭：从开始位置播放到结束位置',
        zhTw: '關閉：從開始位置播放到結束位置',
      );

  String get selectColumnsTitle => pick(ja: '列数を選択', en: 'Select Columns', zhCn: '选择列数', zhTw: '選擇欄數');
  String columnCountOption(int c) => pick(ja: '$c列', en: '$c Cols', zhCn: '$c列', zhTw: '$c欄');

  String get revivalTabFullTitle => pick(
        ja: '保存枠が満タン（12/12個）です',
        en: 'Tab Full (12/12 Clips)',
        zhCn: '保存槽位已满（12/12个）',
        zhTw: '儲存槽位已滿（12/12個）',
      );
  String get revivalTabFullBody => pick(
        ja: '拡張しますか？\n新しいリバイバルタブを購入すると、このクリップをそのタブに保存できます。',
        en: 'Expand now?\nBuy a new Revival tab to save this clip there.',
        zhCn: '要扩容吗？\n购买新的回忆标签页即可将此剪辑保存到该标签页。',
        zhTw: '要擴充嗎？\n購買新的回憶分頁即可將此剪輯儲存到該分頁。',
      );
  String get expandLabel => pick(ja: '拡張する', en: 'Expand', zhCn: '扩容', zhTw: '擴充');
  String get buyRevivalTabTitle => pick(ja: 'リバイバルタブ購入', en: 'Buy Revival Tab', zhCn: '购买回忆标签页', zhTw: '購買回憶分頁');
  String get buyRevivalTabBody => pick(
        ja: '新しいリバイバルタブ（最大12クリップ保存可）を購入します。',
        en: 'Purchase a new Revival tab (holds up to 12 clips).',
        zhCn: '购买新的回忆标签页（最多可保存12个剪辑）。',
        zhTw: '購買新的回憶分頁（最多可儲存12個剪輯）。',
      );
  String get newTabNameLabel => pick(ja: '新しいタブ名', en: 'New Tab Name', zhCn: '新标签页名称', zhTw: '新分頁名稱');

  String get noTrimTargetTitle => pick(
        ja: '切り抜き対象がありません',
        en: 'Nothing to Trim',
        zhCn: '没有可剪辑的录音内容',
        zhTw: '沒有可剪輯的錄音內容',
      );
  String get noTrimTargetBody => pick(
        ja: '録音中にボタンを1回以上押すと、鳴らした時間軸の音を最大15秒まで切り抜いてリバイバルに保存できます。',
        en: 'Tap buttons at least once while recording to trim up to 15s of played audio and save to Revival.',
        zhCn: '录音期间至少点击一次按钮，即可将播放时间轴中的声音剪辑最长15秒并保存到回忆模式。',
        zhTw: '錄音期間至少點擊一次按鈕，即可將播放時間軸中的聲音剪輯最長15秒並儲存到回憶模式。',
      );

  String get trimClipTitle => pick(
        ja: '録音を切り抜き（最大15秒）',
        en: 'Trim Recording (Max 15s)',
        zhCn: '剪辑录音（最长15秒）',
        zhTw: '剪輯錄音（最長15秒）',
      );
  String recordedDurationInfo(String totalSec, int maxSec) => pick(
        ja: '録音時間: ${totalSec}秒（上限 ${maxSec}秒）',
        en: 'Recorded: ${totalSec}s (Max ${maxSec}s)',
        zhCn: '录音时长：${totalSec}秒（上限 ${maxSec}秒）',
        zhTw: '錄音時長：${totalSec}秒（上限 ${maxSec}秒）',
      );
  String trimRangeInfo(String s, String e, String len) => pick(
        ja: '開始: ${s}秒  〜  終了: ${e}秒（長さ: ${len}秒）',
        en: 'Start: ${s}s  –  End: ${e}s (Length: ${len}s)',
        zhCn: '开始：${s}秒  ～  结束：${e}秒（时长：${len}秒）',
        zhTw: '開始：${s}秒  ～  結束：${e}秒（時長：${len}秒）',
      );
  String get targetRevivalTabLabel => pick(
        ja: '保存先リバイバルタブ（12個満タンのタブは選択不可）',
        en: 'Target Revival Tab (Full 12/12 tabs disabled)',
        zhCn: '保存目标回忆标签页（已满12个不可选）',
        zhTw: '儲存目標回憶分頁（已滿12個不可選）',
      );
  String revivalTabOptionLabel(String name, int count, int maxCap, bool full) {
    if (full) {
      return pick(
        ja: '$name ($count/$maxCap 満タン)',
        en: '$name ($count/$maxCap Full)',
        zhCn: '$name ($count/$maxCap 已满)',
        zhTw: '$name ($count/$maxCap 已滿)',
      );
    }
    return '$name ($count/$maxCap)';
  }
  String get previewRangeLabel => pick(ja: '区間を試聴', en: 'Preview Range', zhCn: '试听区间', zhTw: '試聽區間');
  String recordedEventsCountLabel(int n) => pick(
        ja: '記録数: $n件',
        en: 'Events: $n',
        zhCn: '记录数：$n条',
        zhTw: '紀錄數：$n筆',
      );
  String get trimMax15Note => pick(
        ja: '※ 切り抜き上限は15秒です',
        en: '* Max trim length is 15 seconds',
        zhCn: '※ 剪辑上限为15秒',
        zhTw: '※ 剪輯上限為15秒',
      );
  String get exitTrimTitle => pick(ja: '切り抜き画面を終了', en: 'Exit Trimmer', zhCn: '退出剪辑界面', zhTw: '退出剪輯介面');
  String get exitTrimMessage => pick(
        ja: '切り抜き画面を終了しますか？',
        en: 'Exit the trimming screen?',
        zhCn: '要退出剪辑界面吗？',
        zhTw: '要退出剪輯介面嗎？',
      );
  String get exitActionLabel => pick(ja: '終了する', en: 'Exit', zhCn: '退出', zhTw: '結束');
  String get clipNameOptionalTitle => pick(
        ja: 'クリップ名を入力（任意）',
        en: 'Clip Name (Optional)',
        zhCn: '输入剪辑名称（可选）',
        zhTw: '輸入剪輯名稱（選填）',
      );
  String clipNameHint(int nextIdx) => pick(
        ja: '例: 奇跡の瞬間 $nextIdx',
        en: 'e.g. Miracle Moment $nextIdx',
        zhCn: '例：奇迹时刻 $nextIdx',
        zhTw: '例：奇蹟時刻 $nextIdx',
      );
  String get editButtonSettingsTitle => pick(ja: 'ボタン設定', en: 'Button Settings', zhCn: '按键设置', zhTw: '按鍵設定');
  String get exitFullScreenLabel => pick(ja: '全画面解除', en: 'Exit Fullscreen', zhCn: '退出全屏', zhTw: '退出全螢幕');
  String get enterFullScreenLabel => pick(ja: '全画面', en: 'Fullscreen', zhCn: '全屏', zhTw: '全螢幕');
  String get recordLabel => pick(ja: '録音', en: 'Rec', zhCn: '录音', zhTw: '錄音');
  String get stopLabel => pick(ja: '停止', en: 'Stop', zhCn: '停止', zhTw: '停止');
  String stopWithSecLabel(int sec) => pick(
        ja: '停止(${sec}s)',
        en: 'Stop (${sec}s)',
        zhCn: '停止(${sec}s)',
        zhTw: '停止(${sec}s)',
      );
  String get selectDeleteLabel => pick(ja: '選択削除', en: 'Select Del', zhCn: '选择删除', zhTw: '選擇刪除');
  String deleteSelectedCountLabel(int count) => pick(
        ja: '$count件削除',
        en: 'Del ($count)',
        zhCn: '删除($count)',
        zhTw: '刪除($count)',
      );
  String placeRemainingLabel(int rem) => pick(
        ja: '配置(残$rem)',
        en: 'Add ($rem left)',
        zhCn: '添加(剩$rem)',
        zhTw: '新增(剩$rem)',
      );
  String columnsButtonLabel(int cols) => pick(
        ja: '列($cols)',
        en: 'Cols ($cols)',
        zhCn: '列($cols)',
        zhTw: '欄($cols)',
      );
  String autoIntervalLabel(int sec) => pick(
        ja: '自動間隔: $sec秒',
        en: 'Interval: ${sec}s',
        zhCn: '自动间隔：${sec}秒',
        zhTw: '自動間隔：${sec}秒',
      );
  String get revivalEmptyGuideText => pick(
        ja: '他のモードで録音・切り抜き保存した\n「15秒の奇跡」クリップがここに展示されます',
        en: 'Your 15-second "Miracle" clips recorded and trimmed in other modes appear here.',
        zhCn: '在其他模式中录音剪辑保存的\n“15秒奇迹”片段将展示在这里',
        zhTw: '在其他模式中錄音剪輯儲存的\n「15秒奇蹟」片段將展示在這裡',
      );

  String precautionsPageTitle(int page, int total) => pick(
        ja: '必読：注意事項（$page/$total）',
        en: 'Must Read: Precautions ($page/$total)',
        zhCn: '必读：注意事项（$page/$total）',
        zhTw: '必讀：注意事項（$page/$total）',
      );

  String precautionImageOverlayText(int pageIndex) {
    if (pageIndex == 0) {
      return pick(
        ja: '',
        en: 'IMPORTANT NOTICE (1/2)\n'
            '• Try playing with ads first: You can unlock button slots and new tabs by watching ads without paying.\n'
            '• Accidental tap refund: Google Play allows self-service refund requests within 48 hours of purchase.\n'
            '• Separate purchases per mode/tab: Standard, DJ, and Revival tabs are managed independently.',
        zhCn: '重要注意事项（1/2）\n'
            '• 建议先通过广告体验：无需付费观看广告即可增加按键槽位和新增标签页。\n'
            '• 误触退款（48小时内）：根据 Google Play 规则，购买后48小时内可在订单历史记录中申请退款。\n'
            '• 各模式与标签页独立：普通模式、DJ模式、回忆模式各自独立，不会跨模式继承。',
        zhTw: '重要注意事項（1/2）\n'
            '• 建議先透過廣告體驗：無需付費觀看廣告即可增加按鍵槽位與新增分頁。\n'
            '• 誤觸退款（48小時內）：依 Google Play 規範，購買後48小時內可於訂單紀錄申請退款。\n'
            '• 各模式與分頁獨立：一般模式、DJ模式、回憶模式各自獨立，不會跨模式繼承。',
      );
    }
    return pick(
      ja: '',
      en: 'IMPORTANT NOTICE (2/2)\n'
          '• No separate account required: Managed via your Google Play account.\n'
          '• Reinstall / device change: Store purchases can be restored, while local clips and layouts on device are not auto-restored.\n'
          '• High volume warning: Check media volume before playing to avoid sudden loud sound.',
      zhCn: '重要注意事项（2/2）\n'
          '• 无需单独注册账号：通过您的 Google Play 账号进行管理。\n'
          '• 重新安装/更换设备：商店购买记录可恢复，但本地录音剪辑与按键布局不会自动恢复。\n'
          '• 注意高音量：播放前请确认媒体音量，避免突然出现大音量。',
      zhTw: '重要注意事項（2/2）\n'
          '• 無需另外註冊帳號：透過您的 Google Play 帳號進行管理。\n'
          '• 重新安裝/更換裝置：商店購買紀錄可還原，但本機錄音剪輯與按鍵配置不會自動還原。\n'
          '• 注意高音量：播放前請確認媒體音量，避免突然出現大音量。',
    );
  }

  String guideImageOverlayText(int ruleNumber, int pageIndex) {
    return pick(
      ja: '',
      en: 'Guide #$ruleNumber (Page ${pageIndex + 1})\n'
          'Follow the on-screen controls for this feature. See the text guide for full step-by-step details.',
      zhCn: '玩法说明 第$ruleNumber项（第${pageIndex + 1}页）\n'
          '请按照画面提示进行操作，详细步骤请参阅文字说明。',
      zhTw: '玩法說明 第$ruleNumber項（第${pageIndex + 1}頁）\n'
          '請依畫面提示進行操作，詳細步驟請參閱文字說明。',
    );
  }

  List<GuideRuleItem> get localizedGuideRules => [
        GuideRuleItem(
          number: 1,
          title: pick(
            ja: 'その1：ボタンの登録と設定',
            en: '1. Registering & Configuring Buttons',
            zhCn: '第1项：注册与设置按键',
            zhTw: '第1項：註冊與設定按鍵',
          ),
          summary: pick(
            ja: '音源の配置、着せ替え、区間・音量・DJ・ドパガキ設定',
            en: 'Add audio, costumes, range, volume, DJ & Dopagaki settings',
            zhCn: '添加音频、装扮、区间/音量/DJ/多巴胺随机设置',
            zhTw: '新增音訊、裝扮、區間/音量/DJ/多巴胺隨機設定',
          ),
          body: pick(
            ja: '1. ボタンの登録\n'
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
            en: '1. Registering Buttons\n'
                '• Tap "Add" on a tab to register audio from your device or from purchased costume buttons in the SHOP.\n'
                '• Costume buttons let you adjust volume; other buttons also let you edit the name, playback range, and more.\n\n'
                '2. Opening Settings\n'
                '• Double-tap a button label below the button to open settings.\n'
                '• Costume buttons and Revival clips support volume adjustment (and deletion).\n\n'
                '3. Range, Dopagaki & DJ Options\n'
                '• Standard buttons let you set start/end times; enabling Dopagaki (Random Start) starts from a random point in the range.\n'
                '• DJ buttons support Hold or Timed playback (up to the start–end span).\n\n'
                '4. Reordering\n'
                '• In standard modes, long-press and drag buttons to swap positions.',
            zhCn: '1. 注册按键\n'
                '• 点击标签页上的“添加”按钮，可从设备音频或商店已购买的装扮按键中注册音源。\n'
                '• 装扮按键可调整音量，其他音源还可设置按键名称、播放区间与音量等。\n\n'
                '2. 打开设置界面\n'
                '• 双击按键下方的名称标签即可打开设置界面。\n'
                '• 装扮按键与回忆剪辑支持调整音量（及删除）。\n\n'
                '3. 播放区间、多巴胺随机与DJ设置\n'
                '• 普通按键可指定起止位置；开启“多巴胺功能（随机播放）”后会在指定区间内从随机位置开始播放。\n'
                '• DJ模式按键可选择“按住播放”或“指定时长播放”（最长不超过起止区间长度）。\n\n'
                '4. 调整顺序\n'
                '• 在普通模式中长按并拖动按键即可交换位置。',
            zhTw: '1. 註冊按鍵\n'
                '• 點擊分頁上的「新增」按鈕，可從裝置音訊或商店已購買的裝扮按鍵中註冊音源。\n'
                '• 裝扮按鍵可調整音量，其他音源還可設定按鍵名稱、播放區間與音量等。\n\n'
                '2. 開啟設定介面\n'
                '• 連點兩下按鍵下方的名稱標籤即可開啟設定介面。\n'
                '• 裝扮按鍵與回憶剪輯支援調整音量（及刪除）。\n\n'
                '3. 播放區間、多巴胺隨機與DJ設定\n'
                '• 一般按鍵可指定起止位置；開啟「多巴胺功能（隨機播放）」後會在指定區間內從隨機位置開始播放。\n'
                '• DJ模式按鍵可選擇「按住播放」或「指定時長播放」（最長不超過起止區間長度）。\n\n'
                '4. 調整順序\n'
                '• 在一般模式中長按並拖曳按鍵即可交換位置。',
          ),
          imageAssets: const [
            'assets/images/rule_0101.jpg',
            'assets/images/rule_0102.jpg',
            'assets/images/rule_0103.jpg',
          ],
        ),
        GuideRuleItem(
          number: 2,
          title: pick(
            ja: 'その2：タブの説明',
            en: '2. Tabs, Capacity & Columns',
            zhCn: '第2项：标签页说明',
            zhTw: '第2項：分頁說明',
          ),
          summary: pick(
            ja: 'タブ名の変更、追加、モード別のタブとボタン数、列表示',
            en: 'Rename, add tabs, mode limits & column counts',
            zhCn: '重命名、添加标签页、各模式上限与列数显示',
            zhTw: '重新命名、新增分頁、各模式上限與欄數顯示',
          ),
          body: pick(
            ja: '1. タブ名の変え方\n'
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
            en: '1. Renaming Tabs\n'
                '• Double-tap a tab to open the Rename Tab dialog.\n'
                '• Enter a new name and tap Update to save (blank names are ignored).\n\n'
                '2. Adding Tabs\n'
                '• Tap "+" on the right end of the tab bar.\n'
                '• In Standard or DJ mode, enter a name and add via Ad or Purchase.\n'
                '• In Revival mode, buy & add new tabs (up to 12 tabs, up to 12 clips per tab).\n\n'
                '3. Slots by Mode\n'
                '• Standard starts with "Main Exhibit" and DJ starts with "DJ Floor 1", expandable up to 20 slots per tab.\n'
                '• Revival starts with "Revival 1" (up to 12 tabs × 12 clips).\n\n'
                '4. Column Layout\n'
                '• Choose 2, 3, or 4 columns per tab.',
            zhCn: '1. 修改标签页名称\n'
                '• 双击标签页即可打开“重命名标签页”对话框。\n'
                '• 输入新名称并点击“修改”即可保存（仅空白内容不会生效）。\n\n'
                '2. 添加标签页\n'
                '• 点击标签栏右侧的“+”打开添加对话框。\n'
                '• 普通模式与DJ模式输入名称后可通过“看广告添加”或“购买添加”（名称为空无法添加）。\n'
                '• 回忆模式可通过“购买并添加”扩展新标签页（最多12个，每个最多存12个剪辑）。\n\n'
                '3. 各模式初始与上限\n'
                '• 普通模式初始为“主展厅”，DJ模式初始为“DJ舞台1”，单页槽位可通过广告或购买扩充至上限20个。\n'
                '• 回忆模式初始为“回忆1”，最多12个标签页、每页最多12个剪辑。\n\n'
                '4. 列数设置\n'
                '• 通过“列”按钮选择2列、3列或4列，各标签页独立保存。',
            zhTw: '1. 修改分頁名稱\n'
                '• 連點兩下分頁即可開啟「重新命名分頁」對話方塊。\n'
                '• 輸入新名稱並點擊「修改」即可儲存（僅空白內容不會生效）。\n\n'
                '2. 新增分頁\n'
                '• 點擊分頁列右側的「+」開啟新增對話方塊。\n'
                '• 一般模式與DJ模式輸入名稱後可透過「看廣告新增」或「購買新增」（名稱為空無法新增）。\n'
                '• 回憶模式可透過「購買並新增」擴充新分頁（最多12個，每頁最多存12個剪輯）。\n\n'
                '3. 各模式初始與上限\n'
                '• 一般模式初始為「主展廳」，DJ模式初始為「DJ舞台1」，單頁槽位可透過廣告或購買擴充至上限20個。\n'
                '• 回憶模式初始為「回憶1」，最多12個分頁、每頁最多12個剪輯。\n\n'
                '4. 欄數設定\n'
                '• 透過「欄」按鈕選擇2欄、3欄或4欄，各分頁獨立儲存。',
          ),
          imageAssets: const [
            'assets/images/rule_0201.jpg',
            'assets/images/rule_0202.jpg',
            'assets/images/rule_0203.jpg',
          ],
        ),
        GuideRuleItem(
          number: 3,
          title: pick(
            ja: 'その3：選択削除',
            en: '3. Selection Delete',
            zhCn: '第3项：选择删除',
            zhTw: '第3項：選擇刪除',
          ),
          summary: pick(
            ja: '複数選択してまとめて削除する手順',
            en: 'Select multiple items and delete them together',
            zhCn: '多选并批量删除的步骤',
            zhTw: '多選並批次刪除的步驟',
          ),
          body: pick(
            ja: '1. 選択削除モードに入る\n'
                '・ボタンをタップすると選択削除モードになります。\n'
                '・何も選択しないまま押した場合はキャンセルされます。\n\n'
                '2. 削除したい項目を選ぶ\n'
                '・削除したいボタンやリバイバルクリップをタップして選択します（複数選択可）。\n\n'
                '3. 確認して削除する\n'
                '・選択後に削除実行を押すと確認ダイアログが表示され、「はい」を選ぶと選択した項目が削除されます。',
            en: '1. Enter Selection Delete\n'
                '• Tap the Selection Delete button to enter multi-select mode.\n'
                '• Tapping it with nothing selected cancels the mode.\n\n'
                '2. Pick Items\n'
                '• Tap buttons or Revival clips to check one or more items.\n\n'
                '3. Confirm & Delete\n'
                '• Tap delete, confirm in the dialog, and remove the selected items.',
            zhCn: '1. 进入选择删除模式\n'
                '• 点击“选择删除”进入批量选择模式。\n'
                '• 未选择任何项目时再次点击会取消该模式。\n\n'
                '2. 勾选要删除的项目\n'
                '• 点击想要删除的按键或回忆剪辑进行勾选（支持多选）。\n\n'
                '3. 确认并删除\n'
                '• 勾选后点击删除执行，在确认框中选择“是”即可删除所选项目。',
            zhTw: '1. 進入選擇刪除模式\n'
                '• 點擊「選擇刪除」進入批次選取模式。\n'
                '• 未選取任何項目時再次點擊會取消該模式。\n\n'
                '2. 勾選要刪除的項目\n'
                '• 點擊想要刪除的按鍵或回憶剪輯進行勾選（支援多選）。\n\n'
                '3. 確認並刪除\n'
                '• 勾選後點擊刪除執行，在確認框中選擇「是」即可刪除所選項目。',
          ),
          imageAssets: const ['assets/images/rule_0301.jpg'],
        ),
        GuideRuleItem(
          number: 4,
          title: pick(
            ja: 'その4：録音とクリップ',
            en: '4. Recording & Trimming Clips',
            zhCn: '第4项：录音与剪辑片段',
            zhTw: '第4項：錄音與剪輯片段',
          ),
          summary: pick(
            ja: '録音〜切り抜き範囲の調整・試聴とリバイバル保存',
            en: 'Record, adjust trim window, preview & save to Revival',
            zhCn: '录音、调整剪辑范围、试听并保存到回忆模式',
            zhTw: '錄音、調整剪輯範圍、試聽並儲存到回憶模式',
          ),
          body: pick(
            ja: '1. 録音の開始・60秒連続タイムログ・停止\n'
                '・録音ボタンを押すと再生中の音が止まり、録音状態に切り替わります。\n'
                '・60秒を超えても続けられ、直近60秒のタイムログが保たれます。\n'
                '・停止を押すと録音が終了します。\n\n'
                '2. 切り抜き画面での範囲調整と試聴\n'
                '・停止後に開く切り抜き画面で、最大15秒まで切り抜き区間（開始〜終了）を指定して試聴できます。\n\n'
                '3. 保存先タブ・クリップ名の指定とリバイバル保存\n'
                '・保存先リバイバルタブ（1タブ最大12クリップ）とクリップ名を指定して保存すると、リバイバルモードに展示されます。',
            en: '1. Record & Stop\n'
                '• Tap Rec to stop current playback and start recording a rolling 60-second timeline.\n'
                '• Tap Stop to finish recording.\n\n'
                '2. Trim & Preview\n'
                '• Choose a start–end window up to 15 seconds and preview it.\n\n'
                '3. Save to Revival\n'
                '• Pick a non-full Revival tab (max 12 clips per tab), name the clip (optional), and save.',
            zhCn: '1. 开始录音与停止\n'
                '• 点击“录音”会停止当前播放并开始记录最近60秒的时间轴操作。\n'
                '• 点击“停止”结束录音。\n\n'
                '2. 剪辑范围调整与试听\n'
                '• 在剪辑界面中可选择最长15秒的起止区间并试听。\n\n'
                '3. 选择保存标签页与命名\n'
                '• 选择未满（上限12个）的回忆标签页并输入剪辑名称（可选）后保存，即可在回忆模式中展示。',
            zhTw: '1. 開始錄音與停止\n'
                '• 點擊「錄音」會停止目前播放並開始記錄最近60秒的時間軸操作。\n'
                '• 點擊「停止」結束錄音。\n\n'
                '2. 剪輯範圍調整與試聽\n'
                '• 在剪輯介面中可選擇最長15秒的起止區間並試聽。\n\n'
                '3. 選擇儲存分頁與命名\n'
                '• 選擇未滿（上限12個）的回憶分頁並輸入剪輯名稱（選填）後儲存，即可在回憶模式中展示。',
          ),
          imageAssets: const [
            'assets/images/rule_0401.jpg',
            'assets/images/rule_0402.jpg',
          ],
        ),
        GuideRuleItem(
          number: 5,
          title: pick(
            ja: 'その5：単発モード',
            en: '5. Single Mode',
            zhCn: '第5项：单曲切换模式',
            zhTw: '第5項：單曲切換模式',
          ),
          summary: pick(
            ja: '再生中の音を自動で止めてタップした音だけを単独再生',
            en: 'Stops playing audio and plays only the tapped sound',
            zhCn: '自动停止当前声音，仅单独播放点击的音源',
            zhTw: '自動停止目前聲音，僅單獨播放點擊的音源',
          ),
          body: pick(
            ja: '1. モードの切り替え方\n'
                '・上部のモードバーから「単発切替」をタップして選択します（長押しで説明）。\n\n'
                '2. 基本の鳴らし方\n'
                '・ボタンを押すと、再生中の音を自動で止め、タップした音だけを単独再生します。\n\n'
                '3. ドパガキ機能との組み合わせ\n'
                '・ランダム再生ONで指定区間内のランダム位置からテンポよく再生できます。',
            en: '1. Switch Mode\n'
                '• Tap Single in the top mode bar (long-press for description).\n\n'
                '2. Solo Playback\n'
                '• Tapping a button stops any active sound and plays only that button.\n\n'
                '3. With Dopagaki\n'
                '• Turn on random start to jump to random points inside the set range.',
            zhCn: '1. 切换模式\n'
                '• 点击顶部模式栏的“单曲切换”（长按查看说明）。\n\n'
                '2. 单独播放\n'
                '• 点击按键会自动停止当前播放的声音，仅播放所点按键的音源。\n\n'
                '3. 搭配多巴胺随机\n'
                '• 开启随机起点后，可在指定区间内从随机位置快速播放。',
            zhTw: '1. 切換模式\n'
                '• 點擊頂部模式列的「單曲切換」（長按查看說明）。\n\n'
                '2. 單獨播放\n'
                '• 點擊按鍵會自動停止目前播放的聲音，僅播放所點按鍵的音源。\n\n'
                '3. 搭配多巴胺隨機\n'
                '• 開啟隨機起點後，可在指定區間內從隨機位置快速播放。',
          ),
          imageAssets: const ['assets/images/rule_0501.jpg'],
        ),
        GuideRuleItem(
          number: 6,
          title: pick(
            ja: 'その6：同時モード',
            en: '6. Multi Mode (Up to 5)',
            zhCn: '第6项：同时播放模式（最多5个）',
            zhTw: '第6項：同時播放模式（最多5個）',
          ),
          summary: pick(
            ja: '最大5つまで同時に重ねて再生し、個別に停止または一括停止',
            en: 'Layer up to 5 sounds at once and stop individually or all together',
            zhCn: '最多同时叠加播放5个音源，支持单独停止或全部停止',
            zhTw: '最多同時疊加播放5個音源，支援單獨停止或全部停止',
          ),
          body: pick(
            ja: '1. モードの切り替え方\n'
                '・上部のモードバーから「同時(5)」をタップして選択します（長押しで説明）。\n\n'
                '2. 重ね再生の仕組み\n'
                '・複数のボタンを続けてタップすると、最大5つまで同時に重ねて再生できます。\n\n'
                '3. 止め方\n'
                '・再生中のボタンをタップして個別に停止、または「停止」ボタンで一括停止できます。',
            en: '1. Switch Mode\n'
                '• Tap Multi (5) in the top mode bar (long-press for description).\n\n'
                '2. Layering\n'
                '• Tap multiple buttons to layer up to 5 sounds simultaneously.\n\n'
                '3. Stopping\n'
                '• Tap a playing button to stop it individually, or tap Stop to stop all.',
            zhCn: '1. 切换模式\n'
                '• 点击顶部模式栏的“同时(5)”（长按查看说明）。\n\n'
                '2. 叠加播放\n'
                '• 连续点击多个按键，最多可同时叠加播放5个音源。\n\n'
                '3. 停止方式\n'
                '• 再次点击正在播放的按键可单独停止，或点击“停止”全部停止。',
            zhTw: '1. 切換模式\n'
                '• 點擊頂部模式列的「同時(5)」（長按查看說明）。\n\n'
                '2. 疊加播放\n'
                '• 連續點擊多個按鍵，最多可同時疊加播放5個音源。\n\n'
                '3. 停止方式\n'
                '• 再次點擊正在播放的按鍵可單獨停止，或點擊「停止」全部停止。',
          ),
          imageAssets: const ['assets/images/rule_0601.jpg'],
        ),
        GuideRuleItem(
          number: 7,
          title: pick(
            ja: 'その7：タイマーモード',
            en: '7. Auto Timer Mode',
            zhCn: '第7项：自动定时器模式',
            zhTw: '第7項：自動計時器模式',
          ),
          summary: pick(
            ja: '間隔調整とランダム・巡回・1曲リピートの自動再生',
            en: 'Adjust interval and auto-play with Random, Sequential, or Single Repeat',
            zhCn: '调整间隔并按随机/顺序/单曲循环自动播放',
            zhTw: '調整間隔並依隨機/順序/單曲循環自動播放',
          ),
          body: pick(
            ja: '1. モードの切り替え方と間隔調整\n'
                '・上部のモードバーから「自動タイマー」をタップします（長押しで説明）。\n'
                '・スライダーで間隔（3秒〜120秒）を調整でき、ボタンをタップすると自動再生がスタートします。\n\n'
                '2. 3つの再生パターン\n'
                '・右側のボタンで「ランダム」「巡回」「1曲リピート」を切り替えられます（長押しで説明）。\n\n'
                '3. 切り替え時の挙動\n'
                '・パターン切替時は再生中の音が止まり、次の操作から適用されます。',
            en: '1. Interval & Start\n'
                '• Select Auto Timer, set the interval (3s–120s), and tap a button to begin.\n\n'
                '2. Three Patterns\n'
                '• Switch between Random, Sequential, and Single Repeat using the right-hand button (long-press for details).\n\n'
                '3. Pattern Switching\n'
                '• Changing pattern stops current playback and takes effect on the next action.',
            zhCn: '1. 间隔调整与启动\n'
                '• 选择“自动定时器”，通过滑块调整间隔（3秒～120秒），点击按键后开始自动播放。\n\n'
                '2. 三种播放模式\n'
                '• 使用右侧按钮切换“随机”、“顺序”、“单曲循环”（长按查看说明）。\n\n'
                '3. 切换行为\n'
                '• 切换模式时会停止当前声音，从下一次操作起生效。',
            zhTw: '1. 間隔調整與啟動\n'
                '• 選擇「自動計時器」，透過滑桿調整間隔（3秒～120秒），點擊按鍵後開始自動播放。\n\n'
                '2. 三種播放模式\n'
                '• 使用右側按鈕切換「隨機」、「順序」、「單曲循環」（長按查看說明）。\n\n'
                '3. 切換行為\n'
                '• 切換模式時會停止目前聲音，從下一次操作起生效。',
          ),
          imageAssets: const [
            'assets/images/rule_0701.jpg',
            'assets/images/rule_0702.jpg',
          ],
        ),
        GuideRuleItem(
          number: 8,
          title: pick(
            ja: 'その8：SHOPと着せ替え',
            en: '8. SHOP & Costumes',
            zhCn: '第8项：商店与装扮',
            zhTw: '第8項：商店與裝扮',
          ),
          summary: pick(
            ja: '着せ替えSHOPの開き方・試聴回数制限と配置・設定',
            en: 'Open SHOP, daily preview limit (3/day), placing & settings',
            zhCn: '打开装扮商店、每日试听上限（3次/天）、摆放与设置',
            zhTw: '開啟裝扮商店、每日試聽上限（3次/天）、擺放與設定',
          ),
          body: pick(
            ja: '1. 着せ替えSHOPの開き方\n'
                '・タイトル画面やメイン画面上部の「SHOP」から開けます。\n\n'
                '2. 試聴と回数制限（1日3回まで）\n'
                '・猫ボタンをタップすると試聴でき、1アイテムにつき1日3回まで試聴可能です。\n\n'
                '3. 配置と設定\n'
                '・通常タブやDJタブの「配置」＞「着せ替えから選ぶ」から配置でき、名札ダブルタップで音量を調整できます。',
            en: '1. Opening SHOP\n'
                '• Open SHOP from the title screen or top bar.\n\n'
                '2. Previews (3/Day Limit)\n'
                '• Tap a cat button to preview up to 3 times per item per day.\n\n'
                '3. Placing & Volume\n'
                '• Add owned costumes via Add > From Costumes and double-tap labels to adjust volume.',
            zhCn: '1. 打开装扮商店\n'
                '• 可从标题界面或主界面顶部“SHOP”打开。\n\n'
                '2. 试听与次数限制（每日3次）\n'
                '• 点击猫咪按钮可试听，每个项目每天最多可试听3次（每日重置）。\n\n'
                '3. 摆放与设置\n'
                '• 在普通或DJ标签页点击“添加 ＞ 从装扮选择”即可摆放，双击名称标签可调整音量。',
            zhTw: '1. 開啟裝扮商店\n'
                '• 可從標題介面或主介面頂部「SHOP」開啟。\n\n'
                '2. 試聽與次數限制（每日3次）\n'
                '• 點擊貓咪按鈕可試聽，每個項目每天最多可試聽3次（每日重置）。\n\n'
                '3. 擺放與設定\n'
                '• 在一般或DJ分頁點擊「新增 ＞ 從裝扮選取」即可擺放，連點兩下名稱標籤可調整音量。',
          ),
          imageAssets: const ['assets/images/rule_0801.jpg'],
        ),
        GuideRuleItem(
          number: 9,
          title: pick(
            ja: 'その9：DJモード',
            en: '9. DJ Mode',
            zhCn: '第9项：DJ模式',
            zhTw: '第9項：DJ模式',
          ),
          summary: pick(
            ja: 'DJモードの切替とホールド再生・指定時間再生・スライド演奏',
            en: 'Switch to DJ Mode for Hold, Timed playback & slide performance',
            zhCn: '切换DJ模式，体验按住播放、指定时长播放与滑音演奏',
            zhTw: '切換DJ模式，體驗按住播放、指定時長播放與滑音演奏',
          ),
          body: pick(
            ja: '1. DJモードの切り替え方\n'
                '・上部のモードバーから「DJモード」をタップするとDJ専用タブが表示されます。\n\n'
                '2. 再生タイプとスライド演奏\n'
                '・押している間（ホールド）：触れている間だけ鳴り、離すと止まります。\n'
                '・指定時間再生：タッチすると指定時間ぶん独立して重ね再生され、指を滑らせて通過したボタンでも次々と連続再生できます。',
            en: '1. Switch to DJ Mode\n'
                '• Tap DJ Mode in the top bar to view DJ tabs.\n\n'
                '2. Hold, Timed & Slide\n'
                '• Hold plays while pressed and stops on release.\n'
                '• Timed plays independently for the set duration and triggers consecutively as you slide across buttons.',
            zhCn: '1. 切换至DJ模式\n'
                '• 点击顶部模式栏的“DJ模式”即可切换至DJ专用标签页。\n\n'
                '2. 播放类型与滑音演奏\n'
                '• 按住播放（保持）：触摸期间发声，松开即停。\n'
                '• 指定时长播放：触摸后按设定时长独立叠加播放，滑动经过其他按键时也可连续触发。',
            zhTw: '1. 切換至DJ模式\n'
                '• 點擊頂部模式列的「DJ模式」即可切換至DJ專用分頁。\n\n'
                '2. 播放類型與滑音演奏\n'
                '• 按住播放（保持）：觸摸期間發聲，放開即停。\n'
                '• 指定時長播放：觸摸後依設定時長獨立疊加播放，滑動經過其他按鍵時也可連續觸發。',
          ),
          imageAssets: const ['assets/images/rule_0901.jpg'],
        ),
        GuideRuleItem(
          number: 10,
          title: pick(
            ja: 'その10：リバイバルモード',
            en: '10. Revival Mode',
            zhCn: '第10项：回忆模式',
            zhTw: '第10項：回憶模式',
          ),
          summary: pick(
            ja: 'リバイバルタブの切替・クリップ再生・タブと保存枠の管理',
            en: 'Switch Revival tabs, play saved clips & manage tabs/slots',
            zhCn: '切换回忆标签页、播放剪辑片段并管理标签页与槽位',
            zhTw: '切換回憶分頁、播放剪輯片段並管理分頁與槽位',
          ),
          body: pick(
            ja: '1. リバイバルモードの切り替え方\n'
                '・上部のモードバーから「リバイバル」をタップすると、切り抜き保存した「15秒の奇跡」クリップが表示されます。\n\n'
                '2. クリップの再生\n'
                '・クリップをタップすると再生され、再生中にもう一度タップすると停止します。\n\n'
                '3. タブと保存枠の管理\n'
                '・右端の「+」から新しいリバイバルタブを購入でき（最大12タブ、各タブ最大12クリップ）、ダブルタップで名前変更、列数変更も可能です。',
            en: '1. Open Revival Mode\n'
                '• Tap Revival in the top bar to view your saved 15-second clips.\n\n'
                '2. Playing Clips\n'
                '• Tap a clip to play, or tap again while playing to stop.\n\n'
                '3. Manage Tabs & Slots\n'
                '• Buy new Revival tabs with "+" (up to 12 tabs × 12 clips), double-tap tabs to rename, and adjust columns.',
            zhCn: '1. 切换至回忆模式\n'
                '• 点击顶部模式栏的“回忆模式”，可查看已剪辑保存的“15秒奇迹”片段。\n\n'
                '2. 播放剪辑\n'
                '• 点击剪辑即可播放，播放中再次点击可停止。\n\n'
                '3. 管理标签页与槽位\n'
                '• 点击右侧“+”可购买新的回忆标签页（最多12个标签页、每页最多12个剪辑），双击标签页可重命名，也可调整列数。',
            zhTw: '1. 切換至回憶模式\n'
                '• 點擊頂部模式列的「回憶模式」，可查看已剪輯儲存的「15秒奇蹟」片段。\n\n'
                '2. 播放剪輯\n'
                '• 點擊剪輯即可播放，播放中再次點擊可停止。\n\n'
                '3. 管理分頁與槽位\n'
                '• 點擊右側「+」可購買新的回憶分頁（最多12個分頁、每頁最多12個剪輯），連點兩下分頁可重新命名，也可調整欄數。',
          ),
          imageAssets: const ['assets/images/rule_1001.jpg'],
        ),
        GuideRuleItem(
          number: 11,
          title: pick(
            ja: 'その11：コンサートモード',
            en: '11. Concert Mode',
            zhCn: '第11项：演唱会模式',
            zhTw: '第11項：演唱會模式',
          ),
          summary: pick(
            ja: 'コンサートモードの案内（Coming soon...）',
            en: 'Concert Mode info (Coming soon...)',
            zhCn: '演唱会模式说明（敬请期待...）',
            zhTw: '演唱會模式說明（敬請期待...）',
          ),
          body: pick(
            ja: '1. コンサートモードについて\n'
                '・上部のモードバーから「コンサート」を選ぶと案内が表示されます。\n'
                '・現在のバージョンでは準備中（Coming soon...）です。',
            en: '1. About Concert Mode\n'
                '• Selecting Concert in the top bar shows the mode notice.\n'
                '• Currently in development (Coming soon...).',
            zhCn: '1. 关于演唱会模式\n'
                '• 在顶部模式栏选择“演唱会”即可查看提示。\n'
                '• 当前版本仍在准备中（Coming soon...）。',
            zhTw: '1. 關於演唱會模式\n'
                '• 在頂部模式列選擇「演唱會」即可查看提示。\n'
                '• 目前版本仍在準備中（Coming soon...）。',
          ),
          imageAssets: const [],
        ),
      ];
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
    summary: 'コンサートモードの案内（Coming soon...）',
    body:
        '1. コンサートモードについて\n'
        '・上部のモードバーから「コンサート」を選ぶと案内が表示されます。\n'
        '・現在のバージョンでは準備中（Coming soon...）です。',
    imageAssets: [],
  ),
];

class GuideImageViewerDialog extends StatefulWidget {
  final GuideRuleItem rule;
  final String localeCode;

  const GuideImageViewerDialog({
    super.key,
    required this.rule,
    this.localeCode = 'ja',
  });

  @override
  State<GuideImageViewerDialog> createState() => _GuideImageViewerDialogState();
}

class _GuideImageViewerDialogState extends State<GuideImageViewerDialog> {
  int _pageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final i18n = _AppI18n(widget.localeCode);
    final images = widget.rule.imageAssets;
    final hasImages = images.isNotEmpty;
    final totalPages = images.length;
    final overlayText =
        hasImages ? i18n.guideImageOverlayText(widget.rule.number, _pageIndex) : '';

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
                  tooltip: i18n.closeLabel,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Colors.white12),
          Flexible(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: hasImages
                  ? Stack(
                      alignment: Alignment.center,
                      children: [
                        Image.asset(
                          images[_pageIndex],
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 48),
                            child: Text(
                              i18n.imagePreparingLabel,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                        ),
                        if (!i18n.isJa && overlayText.isNotEmpty)
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A0A10),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFF00F0FF),
                                width: 1.4,
                              ),
                            ),
                            child: SingleChildScrollView(
                              child: Text(
                                overlayText,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  height: 1.5,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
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
                            i18n.imagePreparingLabel,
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
                    label: Text(i18n.backLabel),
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
                          ? i18n.proceedLabel
                          : i18n.doneCloseLabel,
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
  final String localeCode;

  const GuideRuleDetailPage({
    super.key,
    required this.rule,
    this.onEnsureSplashBgm,
    this.localeCode = 'ja',
  });

  @override
  Widget build(BuildContext context) {
    final i18n = _AppI18n(localeCode);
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
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        '画像準備中',
                        style: TextStyle(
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
                            child: GuideImageViewerDialog(rule: rule, localeCode: localeCode),
                          ),
                        );
                      },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(
                        hasImages
                            ? '説明画像を見る（${rule.imageAssets.length}枚）'
                            : '説明画像（画像準備中）',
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
  final String localeCode;

  const GuideRuleListPage({
    super.key,
    this.onEnsureSplashBgm,
    this.localeCode = 'ja',
  });

  @override
  Widget build(BuildContext context) {
    final i18n = _AppI18n(localeCode);
    final rules = i18n.localizedGuideRules;
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A10),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12121D),
        title: const Text(
          '遊び方一覧（その1〜その11）',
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
                      localeCode: localeCode,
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
                    color: rule.number <= 3
                        ? const Color(0xFF00F0FF).withOpacity(0.55)
                        : Colors.white12,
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

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
  final String localeCode;

  const _StartupPrecautionsPageViewerDialog({
    this.localeCode = 'ja',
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
    final i18n = _AppI18n(widget.localeCode);
    final totalPages = _imagePaths.length;
    final overlayText = i18n.precautionImageOverlayText(_pageIndex);

    return Dialog(
      backgroundColor: const Color(0xFF141422),
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFFFD54F), width: 1.6),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
                    i18n.precautionsPageTitle(_pageIndex + 1, totalPages),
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
          Flexible(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Image.asset(
                    _imagePaths[_pageIndex],
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Image.asset(
                      _fallbackPaths[_pageIndex],
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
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
                  if (!i18n.isJa && overlayText.isNotEmpty)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0A0A10),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFFFFD54F),
                          width: 1.4,
                        ),
                      ),
                      child: SingleChildScrollView(
                        child: Text(
                          overlayText,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            height: 1.5,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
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
                  label: Text(i18n.backLabel),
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
                        ? i18n.nextLabel
                        : i18n.confirmLabel,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrecautionsTextAndImageDialog extends StatelessWidget {
  final VoidCallback? onEnsureSplashBgm;

  const _PrecautionsTextAndImageDialog({
    this.onEnsureSplashBgm,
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
    return AlertDialog(
      backgroundColor: const Color(0xFF141422),
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFFFD54F), width: 1.5),
      ),
      title: const Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: Color(0xFFFFD54F),
            size: 22,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              '必読：お金とご利用に関する大切な注意事項',
              style: TextStyle(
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
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.recommend,
                        color: Color(0xFFFF2A85),
                        size: 18,
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'まずは広告のみで遊ぶことをお勧めします',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFF80B5),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Text(
                    '本アプリは課金をしなくても、広告視聴によってボタン枠の追加や新しいタブの追加を行い、十分に遊ぶことができます。\nまずは広告機能で操作感や楽しみ方をお試しください。',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.55,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildSection(
              title: '1. 誤タップ返金（48時間以内）について',
              body:
                  'Google Play の規定により、誤操作や意図しない購入の場合、購入から48時間以内であれば Google Play ストアの注文履歴・ヘルプからユーザー様ご自身で返金リクエストが可能です。\n'
                  '48時間を超えると自動返金の対象外となる場合があります。購入前の確認画面を必ずご確認ください。',
            ),
            const SizedBox(height: 10),
            _buildSection(
              title: '2. タブ購入はモード・タブごとに個別です',
              body:
                  '本アプリは「通常系モード（単発・同時・タイマー）」「DJモード」「リバイバルモード」でタブが完全に分かれています。\n'
                  '・別モード・別タブへの枠や購入の引き継ぎはありません。\n'
                  '・枠拡張やタブ追加は各モード・タブごとに個別購入（または広告視聴）が必要となります。',
            ),
            const SizedBox(height: 10),
            _buildSection(
              title: '3. アカウント登録不要（Googleアカウント前提）',
              body:
                  'アプリ独自の会員登録やログインは一切不要です。\n'
                  'Google Play アカウントを通じて安全に課金や購入管理が行われますので、アプリ起動後すぐにご利用いただけます。',
            ),
            const SizedBox(height: 10),
            _buildSection(
              title: '4. 再DL・機種変時の購入履歴とローカルデータ',
              body:
                  'ストアでの購入履歴は同じ Google アカウントで復元可能です。\n'
                  '※ただし端末内に保存された録音クリップやボタン配置などのローカルデータは、アプリの再インストールや機種変更時に自動復元されません。',
            ),
            const SizedBox(height: 10),
            _buildSection(
              title: '5. 大音量再生にご注意',
              body:
                  '端末のメディア音量設定や登録した音源ファイルの音量レベルにより、突然大音量で音声が流れる可能性があります。\n'
                  'イヤホン使用時や周囲の環境に合わせ、事前に端末の音量を下げてご確認ください。',
            ),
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
              builder: (_) => const PopScope(
                canPop: false,
                child: _StartupPrecautionsPageViewerDialog(),
              ),
            );
          },
          icon: const Icon(Icons.photo_library_outlined, size: 17),
          label: const Text(
            '画像でも確認（2枚）',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFFFD54F),
            foregroundColor: Colors.black,
          ),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            '確認',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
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
  static bool _startupPrecautionsShownThisSession = false;

  bool _navigated = false;
  bool _shopOpen = false;
  bool _guideOpen = false;
  bool _precautionsOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_startSplashBgm());
    if (!_startupPrecautionsShownThisSession) {
      _startupPrecautionsShownThisSession = true;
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
          localeCode: widget.controller.localeCode,
        ),
      ),
    );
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
    if (state != AppLifecycleState.resumed) {
      unawaited(_stopSplashBgm());
    } else if (!_navigated && !_shopOpen && mounted) {
      unawaited(_startSplashBgm());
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
        builder: (_) => MuseumHomePage(controller: widget.controller, localeCode: widget.controller.localeCode),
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
          onEnsureSplashBgm: () => unawaited(_startSplashBgm()),
          localeCode: widget.controller.localeCode,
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
    unawaited(_bgmPlayer.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A10),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth > 0 ? constraints.maxWidth : 360.0;
            final h = constraints.maxHeight > 0 ? constraints.maxHeight : 640.0;
            return SizedBox(
              width: w,
              height: h,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      'assets/images/bg_kidou_up.gif',
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0, 0.34),
                    child: FractionallySizedBox(
                      widthFactor: 0.72,
                      heightFactor: 0.13,
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: _onLetsPlayTap,
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(0, 0.56),
                    child: FractionallySizedBox(
                      widthFactor: 0.72,
                      heightFactor: 0.13,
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
                    child: FractionallySizedBox(
                      widthFactor: 0.72,
                      heightFactor: 0.13,
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: _onHowToPlayTap,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: AnimatedBuilder(
                      animation: widget.controller,
                      builder: (context, _) {
                        final lang = widget.controller.appLanguage;
                        final zhVar = widget.controller.zhVariant;
                        final langTitle = lang == AppLanguage.ja
                            ? '日本語'
                            : (lang == AppLanguage.en ? 'English' : '中文');

                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Material(
                              color: const Color(0xFF141422).withOpacity(0.94),
                              borderRadius: BorderRadius.circular(20),
                              elevation: 6,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () =>
                                    widget.controller.cycleStartupLanguage(),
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
                                        size: 16,
                                        color: Color(0xFF00F0FF),
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        langTitle,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            if (lang == AppLanguage.zh) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF141422)
                                      .withOpacity(0.94),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: const Color(0xFFFF2A85),
                                    width: 1.3,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      borderRadius: BorderRadius.circular(15),
                                      onTap: () => widget.controller
                                          .setZhVariant(ZhVariant.zhCn),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: zhVar == ZhVariant.zhCn
                                              ? const Color(0xFFFF2A85)
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(15),
                                        ),
                                        child: const Text(
                                          '简体',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(15),
                                      onTap: () => widget.controller
                                          .setZhVariant(ZhVariant.zhTw),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: zhVar == ZhVariant.zhTw
                                              ? const Color(0xFFFF2A85)
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(15),
                                        ),
                                        child: const Text(
                                          '繁體',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                  Positioned(
                    right: 12,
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
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFFFFD54F),
                              width: 1.5,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                size: 16,
                                color: Color(0xFFFFD54F),
                              ),
                              SizedBox(width: 4),
                              Text(
                                '必読お願いします!!',
                                style: TextStyle(
                                  fontSize: 12,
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
  final resolvedLocale = controller.localeCode;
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
                    _AppI18n(resolvedLocale).remainingPreviewLabel(remainPreview),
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
                                    title: Text(_AppI18n(resolvedLocale).purchaseConfirmTitle),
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
                                        child: Text(_AppI18n(resolvedLocale).purchaseButtonLabel),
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
                        owned ? _AppI18n(resolvedLocale).ownedBadgeLabel : '￥0',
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
            title: Text(_AppI18n(resolvedLocale).shopTitle),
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
                          buildThreeColumnSection(_AppI18n(resolvedLocale).shopVoiceSection, voiceItems),
                          const SizedBox(height: 8),
                          buildThreeColumnSection(_AppI18n(resolvedLocale).shopSongSection, songItems),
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
  final String? localeCode;

  const MuseumHomePage({super.key, this.controller, this.localeCode});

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

  _AppI18n get i18n => _AppI18n(widget.localeCode ?? controller.localeCode);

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
    if (state != AppLifecycleState.resumed) {
      controller.stopAllPlayback();
      controller.stopPreviewPlayback();
    }
  }

  void _onControllerUpdated() {
    if (controller.glitchNonce != _lastSeenGlitchNonce) {
      _lastSeenGlitchNonce = controller.glitchNonce;
      _shakeController.forward(from: 0);
      _glitchController.forward(from: 0);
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
        return 'コンサートモードです（𝙲𝚘𝚖𝚒𝚗𝚐 𝚜𝚘𝚘𝚗...）。';
    }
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
            title: Text(i18n.selectionDeleteConfirmTitle),
            content: Text(i18n.abortSelectionDeleteMessage),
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
            title: Text(i18n.selectionDeleteConfirmTitle),
            content: Text(i18n.confirmDeleteCountMessage(count)),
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
        _showBriefToast(i18n.deletedCountToast(count), seconds: 2);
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
                  selectedRule == null ? '遊び方一覧（11項目）' : selectedRule!.title,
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
                label: const Text(
                  'タイトルに戻る',
                  style: TextStyle(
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
                    itemCount: kGuideRules.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 8,
                      color: Colors.white12,
                    ),
                    itemBuilder: (_, idx) {
                      final rule = kGuideRules[idx];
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
                label: const Text('一覧に戻る'),
              )
            else
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GuideRuleListPage(localeCode: i18n.code),
                    ),
                  );
                },
                icon: const Icon(Icons.menu_book, size: 16),
                label: const Text('遊び方を詳しく'),
              ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF00F0FF),
                foregroundColor: Colors.black,
              ),
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                '閉じる',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRenameTabDialog(LabelModel tab) async {
    if (controller.isSelectionDeleteMode) {
      _showBriefToast(i18n.inSelectionDeleteToast, seconds: 2);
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
          title: Text(i18n.renameTabTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: i18n.renameTabHint,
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
              child: Text(i18n.changeLabel),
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
          title: Text(i18n.notEnoughSlotsTitle),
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
              child: Text(i18n.adPlus2Label),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await controller.grantExtraButtonsForCurrentTab(
                  fullPurchase: true,
                );
              },
              child: Text(i18n.buyMax20Label),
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
              title: Text(i18n.mockAdTitle),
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
      _showBriefToast(i18n.inSelectionDeleteToast, seconds: 2);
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
                child: Text(i18n.addByAd4Label),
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
                          owned ? i18n.purchasedBadgeLabel : i18n.unpurchasedBadgeLabel,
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
                children: [
                  Text(i18n.selectCostumeTitle),
                  const SizedBox(height: 6),
                  Text(
                    i18n.doubleTapToSelectHint,
                    style: const TextStyle(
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
                            Text(
                              i18n.ownedOnlyLabel,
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
                                  i18n.noOwnedButtonsLabel,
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
                    title: Text(i18n.timedPlaybackTitle),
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
                              title: Text(i18n.deleteButtonDialogTitle),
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
                                  child: Text(i18n.deleteActionLabel),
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
                      label: Text(i18n.deleteThisButtonLabel),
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
                child: Text(i18n.saveLabel),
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
      _showBriefToast(i18n.inSelectionDeleteToast, seconds: 2);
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
            title: Text(
              i18n.chooseRegisterMethodTitle,
              textAlign: TextAlign.center,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  i18n.chooseRegisterMethodBody,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13.5, height: 1.5),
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
                    child: Text(
                      i18n.fromDeviceLabel,
                      style: const TextStyle(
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
                    child: Text(
                      i18n.fromCostumeLabel,
                      style: const TextStyle(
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
      _showBriefToast(i18n.inSelectionDeleteToast, seconds: 2);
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
                      decoration: InputDecoration(labelText: i18n.buttonNameFieldLabel),
                    ),
                    const SizedBox(height: 12),
                    if (isDjTab) ...[
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(i18n.timedPlaybackTitle),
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
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(i18n.dopagakiRandomTitle),
                        subtitle: Text(
                          dopagakiRandom
                              ? 'ON: 開始位置〜終了位置の間でランダム再生'
                              : 'OFF: 開始位置から終了位置まで再生',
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
                                  title: Text(i18n.deleteButtonDialogTitle),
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
                                      child: Text(i18n.deleteActionLabel),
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
                          label: Text(i18n.deleteThisButtonLabel),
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
                  child: Text(i18n.saveLabel),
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
      _showBriefToast(i18n.inSelectionDeleteToast, seconds: 2);
      return;
    }
    final selected = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: const Color(0xFF151522),
        title: Text(i18n.selectColumnsTitle),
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
          title: Text(i18n.selectionDeleteConfirmTitle),
          content: Text(i18n.confirmDeleteCountMessage(count)),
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
      _showBriefToast(i18n.deletedCountToast(count), seconds: 2);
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
          title: Text(i18n.revivalTabFullTitle),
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
              child: Text(i18n.expandLabel),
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
          title: Text(i18n.buyRevivalTabTitle),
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
                decoration: InputDecoration(labelText: i18n.newTabNameLabel),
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
    await controller.stopAllPlayback();
    if (!mounted) return;

    final events = controller.recordedEvents;
    final int totalRecordedMs = controller.totalRecordedTimelineMs;
    if (events.isEmpty || totalRecordedMs <= 0) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF151522),
          title: Text(i18n.noTrimTargetTitle),
          content: const Text(
            '録音中にボタンを1回以上押すと、鳴らした時間軸の音を最大15秒まで切り抜いてリバイバルに保存できます。',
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
            final double spanSec = max<double>(0.0, clipEndSec - clipStartSec);
            final revTabs = controller.revivalLabels;

            return AlertDialog(
              backgroundColor: const Color(0xFF151522),
              title: Text(i18n.trimClipTitle),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _AlignedRangeBar(
                      labelText:
                          '録音時間: ${totalRecordedSec.toStringAsFixed(1)}秒（上限 ${MuseumController.maxClipDurationSec}秒）',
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
                        const maxSpan = 15.0;
                        if (nextE - nextS > maxSpan) {
                          if (thumb == 'start') {
                            nextE = min<double>(totalRecordedSec, nextS + maxSpan);
                          } else {
                            nextS = max<double>(0.0, nextE - maxSpan);
                          }
                        }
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
                          label: Text(
                            i18n.previewRangeLabel,
                            style: const TextStyle(fontSize: 12),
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
                    if (spanSec > 15.01)
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text(
                          i18n.trimMax15Note,
                          style: const TextStyle(fontSize: 11, color: Colors.orangeAccent),
                        ),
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
                          title: Text(i18n.exitTrimTitle),
                          content: Text(i18n.exitTrimMessage),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(closeCtx, false),
                              child: const Text('キャンセル'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(closeCtx, true),
                              child: Text(i18n.exitActionLabel),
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
                      _showBriefToast(i18n.alreadySavedToast, seconds: 2);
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
                          title: Text(i18n.clipNameOptionalTitle),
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
                              child: Text(i18n.saveActionLabel),
                            ),
                          ],
                        ),
                      ),
                    );

                    if (confirmedName == null) return;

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
                      _showBriefToast(i18n.savedToast, seconds: 2);
                    }
                  },
                  child: Text(i18n.saveLabel),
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
      _showBriefToast(i18n.inSelectionDeleteToast, seconds: 2);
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
            title: Text(i18n.editButtonSettingsTitle),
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
                            title: Text(i18n.deleteButtonDialogTitle),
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
                                child: Text(i18n.deleteActionLabel),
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
                    label: Text(i18n.deleteThisButtonLabel),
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
                child: Text(i18n.saveLabel),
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
        _showBriefToast(i18n.deletedToast, seconds: 2);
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

        return Scaffold(
          body: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                bgAssetPath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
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
                            Expanded(child: _buildMainContent()),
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
            InkWell(
              onTap: _showAppGuideDialog,
              borderRadius: BorderRadius.circular(6),
              child: const Padding(
                padding: EdgeInsets.only(right: 8, top: 4, bottom: 4),
                child: Icon(Icons.menu, size: 19, color: Colors.white),
              ),
            ),
            const Expanded(
              child: Text(
                'ドパガキミュージアム',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
            InkWell(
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
            InkWell(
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
                    i18n.exitFullScreenLabel,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF00F0FF)),
                  ),
                ],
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
                InkWell(
                  onTap: _showAppGuideDialog,
                  borderRadius: BorderRadius.circular(6),
                  child: const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Icon(Icons.menu, size: 20, color: Colors.white),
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
                InkWell(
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
                InkWell(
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
                        i18n.enterFullScreenLabel,
                        style: const TextStyle(fontSize: 11, color: Color(0xFF00F0FF)),
                      ),
                    ],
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
                      showCenterFrontNotice(
                        context,
                        '𝙲𝚘𝚖𝚒𝚗𝚐 𝚜𝚘𝚘𝚗...',
                        seconds: 2,
                      );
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
                          await controller.selectLabel(tab.id);
                        },
                        onDoubleTap: () => _showRenameTabDialog(tab),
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
                InkWell(
                  onTap: _showAddTabDialog,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(Icons.add, size: 15, color: Colors.white70),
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
    final lbl = controller.currentLabel;
    final remaining = lbl.remainingButtons;
    final isRevival = controller.currentMode == PlayMode.revival;
    final isSelDel = controller.isSelectionDeleteMode;
    final selCount = controller.selectedDeleteCount;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      color: const Color(0xFF0E0E17).withOpacity(0.82),
      child: Row(
        children: [
          if (!isRevival) ...[
            FilledButton.icon(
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
                  _showBriefToast(i18n.inSelectionDeleteToast, seconds: 2);
                  return;
                }
                final started = await controller.toggleBufferRecording();
                if (started) {
                  _showBriefToast(i18n.startRecordingToast, seconds: 1);
                } else {
                  _showBriefToast(i18n.stopRecordingToast, seconds: 1);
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
                    : i18n.recordLabel,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 5),
          ],
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD62839),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
              minimumSize: const Size(0, 30),
            ),
            onPressed: () => controller.stopAllPlayback(),
            icon: const Icon(Icons.stop, size: 13),
            label: Text(
              i18n.stopLabel,
              style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 5),
          FilledButton(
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
          const Spacer(),
          if (!isRevival) ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF2A85),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                minimumSize: const Size(0, 30),
              ),
              onPressed: _onPlaceButtonPressed,
              icon: const Icon(Icons.add_box_outlined, size: 13),
              label: Text(
                '配置(残$remaining)',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 5),
          ],
          OutlinedButton(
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
        ],
      ),
    );
  }

  Widget _buildAutoTimerBar() {
    final pattern = controller.autoTimerPattern;
    final patternLabel = _autoTimerPatternLabel(pattern);
    final patternIcon = _autoTimerPatternIcon(pattern);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      color: const Color(0xFF181828).withOpacity(0.88),
      child: Row(
        children: [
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
          const SizedBox(width: 4),
          GestureDetector(
            onTap: () {
              if (controller.isSelectionDeleteMode) {
                _showBriefToast(i18n.inSelectionDeleteToast, seconds: 2);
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

  Widget _buildMainContent() {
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
      return Center(
        child: Text(
          i18n.revivalEmptyGuideText,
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
