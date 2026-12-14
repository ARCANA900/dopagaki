import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'museum_controller.dart';

/// Centralized multilingual dictionary for UI, dialogs, guides, and image-based explanations.
class AppI18n {
  final AppLanguage lang;
  const AppI18n(this.lang);

  bool get isJa => lang == AppLanguage.ja;
  bool get isEn => lang == AppLanguage.en;
  bool get isZhCn => lang == AppLanguage.zhCn;
  bool get isZhTw => lang == AppLanguage.zhTw;

  String get appTitle {
    switch (lang) {
      case AppLanguage.ja:
        return 'ドパガキミュージアム';
      case AppLanguage.en:
        return 'Dopagaki Museum';
      case AppLanguage.zhCn:
        return '多巴胺博物馆';
      case AppLanguage.zhTw:
        return '多巴胺博物館';
    }
  }

  String get languageLabel {
    switch (lang) {
      case AppLanguage.ja:
        return '言語';
      case AppLanguage.en:
        return 'Language';
      case AppLanguage.zhCn:
        return '语言';
      case AppLanguage.zhTw:
        return '語言';
    }
  }

  String get close => isEn ? 'Close' : (isZhCn ? '关闭' : (isZhTw ? '關閉' : '閉じる'));
  String get cancel => isEn ? 'Cancel' : (isZhCn ? '取消' : (isZhTw ? '取消' : 'キャンセル'));
  String get save => isEn ? 'Save' : (isZhCn ? '保存' : (isZhTw ? '儲存' : '保存'));
  String get confirm => isEn ? 'OK' : (isZhCn ? '确认' : (isZhTw ? '確認' : '確認'));
  String get yes => isEn ? 'Yes' : (isZhCn ? '是' : (isZhTw ? '是' : 'はい'));
  String get no => isEn ? 'No' : (isZhCn ? '否' : (isZhTw ? '否' : 'いいえ'));
  String get back => isEn ? 'Back' : (isZhCn ? '返回' : (isZhTw ? '返回' : '戻る'));
  String get next => isEn ? 'Next' : (isZhCn ? '下一步' : (isZhTw ? '下一步' : '次へ'));
  String get proceed => isEn ? 'Forward' : (isZhCn ? '前进' : (isZhTw ? '前進' : '進む'));
  String get doneClose => isEn
      ? 'Done (Close)'
      : (isZhCn ? '完成（关闭）' : (isZhTw ? '完成（關閉）' : '完了（閉じる）'));

  String get imagePreparing => isEn
      ? 'Image coming soon...'
      : (isZhCn ? '图片准备中...' : (isZhTw ? '圖片準備中...' : '画像準備中'));

  String get imageLoadFailed => isEn
      ? 'Could not load guide image'
      : (isZhCn ? '无法加载说明图片' : (isZhTw ? '無法載入說明圖片' : '注意事項画像を読み込めませんでした'));

  String pageCounter(int current, int total) {
    if (isEn) return '$current / $total';
    if (isZhCn) return '（$current/$total）';
    if (isZhTw) return '（$current/$total）';
    return '（$current/$total）';
  }

  String viewImagesButton(int count) {
    if (isEn) return 'View Guide Images ($count)';
    if (isZhCn) return '查看说明图片（$count张）';
    if (isZhTw) return '查看說明圖片（$count張）';
    return '説明画像を見る（$count枚）';
  }

  String viewImagesTwoButton() {
    if (isEn) return 'View Images (2)';
    if (isZhCn) return '看图确认（2张）';
    if (isZhTw) return '看圖確認（2張）';
    return '画像でも確認（2枚）';
  }

  String get guideListTitle {
    switch (lang) {
      case AppLanguage.ja:
        return '遊び方一覧（その1〜その11）';
      case AppLanguage.en:
        return 'How to Play (1–11)';
      case AppLanguage.zhCn:
        return '玩法一览（第1～11项）';
      case AppLanguage.zhTw:
        return '玩法一覽（第1～11項）';
    }
  }

  String get guideDialogTitle {
    switch (lang) {
      case AppLanguage.ja:
        return '遊び方一覧（11項目）';
      case AppLanguage.en:
        return 'How to Play (11 Topics)';
      case AppLanguage.zhCn:
        return '玩法一览（11项）';
      case AppLanguage.zhTw:
        return '玩法一覽（11項）';
    }
  }

  String get backToTitle => isEn
      ? 'Title'
      : (isZhCn ? '返回标题' : (isZhTw ? '返回標題' : 'タイトルに戻る'));

  String get detailGuideButton => isEn
      ? 'Detailed Guide'
      : (isZhCn ? '详细玩法' : (isZhTw ? '詳細玩法' : '遊び方を詳しく'));

  String get mustReadBadge => isEn
      ? 'Must Read!'
      : (isZhCn ? '必读说明!!' : (isZhTw ? '必讀說明!!' : '必読お願いします!!'));

  String get precautionsTitle => isEn
      ? 'Important Notes on Purchases & Usage'
      : (isZhCn
          ? '必读：关于付费与使用的注意事项'
          : (isZhTw ? '必讀：關於付費與使用的注意事項' : '必読：お金とご利用に関する大切な注意事項'));

  String get precautionsViewerTitle => isEn
      ? 'Important Precautions Before Playing'
      : (isZhCn ? '使用前的重要注意事项' : (isZhTw ? '使用前的重要注意事項' : 'ご利用前の大切な注意事項'));

  String get adRecommendedTitle => isEn
      ? 'We recommend enjoying with ads first'
      : (isZhCn ? '建议先仅通过广告体验游玩' : (isZhTw ? '建議先僅透過廣告體驗遊玩' : 'まずは広告のみで遊ぶことをお勧めします'));

  String get adRecommendedBody {
    switch (lang) {
      case AppLanguage.en:
        return 'You can add button slots and new tabs by watching ads without making purchases.\nTry out the controls and features with ads first.';
      case AppLanguage.zhCn:
        return '即使不付费，也可以通过观看广告增加按钮槽位和添加新标签页，尽情体验游玩。\n建议先通过广告功能熟悉操作与玩法。';
      case AppLanguage.zhTw:
        return '即使不付費，也可以透過觀看廣告增加按鈕欄位與新增分頁，盡情體驗遊玩。\n建議先透過廣告功能熟悉操作與玩法。';
      case AppLanguage.ja:
        return '本アプリは課金をしなくても、広告視聴によってボタン枠の追加や新しいタブの追加を行い、十分に遊ぶことができます。\nまずは広告機能で操作感や楽しみ方をお試しください。';
    }
  }

  List<(String title, String body)> get precautionSections {
    switch (lang) {
      case AppLanguage.en:
        return [
          (
            '1. Refunds Within 48 Hours',
            'Under Google Play policies, users can request a refund within 48 hours of purchase via Google Play order history/help for accidental or unintended purchases.\nAfter 48 hours, automatic refunds may no longer apply. Please check confirmation screens carefully.',
          ),
          (
            '2. Tab Purchases Are Per Mode & Tab',
            'Tabs are separated across Standard modes (Single / Multi / Timer), DJ Mode, and Revival Mode.\n・Slots and purchases do not transfer across other modes or tabs.\n・Slot expansions and tab additions apply individually per mode/tab.',
          ),
          (
            '3. No Separate Account Registration',
            'No separate app account or login is required.\nPurchases are managed through your Google Play account so you can start right away.',
          ),
          (
            '4. Reinstalls, Device Changes & Local Data',
            'Store purchase history can be restored with the same Google account.\n※Local data such as recorded clips and button layouts is not automatically restored upon reinstall or device change.',
          ),
          (
            '5. Watch Out for Loud Volume',
            'Depending on device media volume or audio file loudness, sudden loud playback may occur.\nLower your device volume beforehand when using headphones or in quiet places.',
          ),
        ];
      case AppLanguage.zhCn:
        return [
          (
            '1. 48小时内误操作退款说明',
            '根据 Google Play 政策，若发生误操作或非本意购买，可在购买后48小时内通过 Google Play 商店订单记录/帮助自助申请退款。\n超过48小时后可能无法自动退款，购买前请务必确认。',
          ),
          (
            '2. 标签页购买按模式与分标签页独立计算',
            '本应用将“常规模式（单发/同时/定时器）”“DJ模式”“回忆模式”的标签页完全分开。\n・槽位与购买不会跨模式或跨标签页继承。\n・槽位扩充与新增标签页需按对应模式/标签页单独处理（或看广告）。',
          ),
          (
            '3. 无需单独注册账号（基于 Google 账号）',
            '无需注册应用专属账号或登录。\n通过 Google Play 账号安全管理购买记录，启动后即可立即使用。',
          ),
          (
            '4. 重装/换机时的购买记录与本地数据',
            '商店购买记录可通过同一 Google 账号恢复。\n※但保存在设备本地的录音片段和按钮布局等本地数据，在重装应用或更换设备时不会自动恢复。',
          ),
          (
            '5. 请注意音量过大',
            '受设备媒体音量设置或音频文件响度影响，可能会突然播放出较大声音。\n佩戴耳机或处于周围环境安静时，请事先调低设备音量。',
          ),
        ];
      case AppLanguage.zhTw:
        return [
          (
            '1. 48小時內誤觸退款說明',
            '依 Google Play 規定，若發生誤操作或非本意購買，可在購買後48小時內透過 Google Play 商店訂單紀錄／說明自助申請退款。\n超過48小時後可能無法自動退款，購買前請務必確認。',
          ),
          (
            '2. 分頁購買依模式與各分頁獨立計算',
            '本應用程式將「一般模式（單發／同時／計時器）」「DJ模式」「回憶模式」的分頁完全分開。\n・欄位與購買不會跨模式或跨分頁繼承。\n・欄位擴充與新增分頁需依各模式／分頁個別處理（或看廣告）。',
          ),
          (
            '3. 無需註冊帳號（以 Google 帳號為前提）',
            '無需註冊應用程式專屬帳號或登入。\n透過 Google Play 帳號安全管理購買紀錄，啟動後即可立即使用。',
          ),
          (
            '4. 重裝／換機時的購買紀錄與本機資料',
            '商店購買紀錄可透過同一個 Google 帳號還原。\n※但儲存在裝置本機的錄音片段與按鈕配置等本機資料，在重新安裝或更換裝置時不會自動還原。',
          ),
          (
            '5. 請留意音量過大',
            '受裝置媒體音量設定或音訊檔案響度影響，可能會突然播放出較大聲音。\n使用耳機或於周圍環境安靜時，請事先調低裝置音量。',
          ),
        ];
      case AppLanguage.ja:
        return [];
    }
  }

  /// Image-based guide captions paired with each image asset in the viewer.
  /// Every image shown in `GuideImageViewerDialog` displays a localized explanation
  /// alongside the image so image-based guidance matches the selected language.
  String guideImageCaption(GuideRuleItem rule, int pageIndex) {
    final asset = (pageIndex >= 0 && pageIndex < rule.imageAssets.length)
        ? rule.imageAssets[pageIndex]
        : '';
    switch (asset) {
      case 'assets/images/rule_0101.jpg':
        if (isEn) return 'Step 1-1: Tap "Place" on a tab to pick a local audio file or an owned costume button.';
        if (isZhCn) return '说明 1-1：点击标签页的“配置”，可选择设备音频文件或已购买的换装按钮。';
        if (isZhTw) return '說明 1-1：點擊分頁的「配置」，可選擇裝置音訊檔案或已購買的換裝按鈕。';
        return '画像説明（その1-1）：タブの「配置」から端末の音源や購入済み着せ替えボタンを選んで登録します。';
      case 'assets/images/rule_0102.jpg':
        if (isEn) return 'Step 1-2: Double-tap a button label below the pad to open its settings (range, volume, random, DJ type).';
        if (isZhCn) return '说明 1-2：双击按钮下方的名称牌可打开设置（播放区间、音量、随机、DJ类型）。';
        if (isZhTw) return '說明 1-2：雙擊按鈕下方的名稱牌可開啟設定（播放區間、音量、隨機、DJ類型）。';
        return '画像説明（その1-2）：ボタン下の名札をダブルタップすると、再生区間・音量・ランダム・DJ設定を開けます。';
      case 'assets/images/rule_0103.jpg':
        if (isEn) return 'Step 1-3: Long-press and drag buttons in standard modes to swap or reorder positions.';
        if (isZhCn) return '说明 1-3：在常规模式中长按并拖动按钮，即可调整或交换位置。';
        if (isZhTw) return '說明 1-3：在一般模式中長按並拖曳按鈕，即可調整或交換位置。';
        return '画像説明（その1-3）：通常系モードではボタンを長押し＆ドラッグして配置順を入れ替えられます。';
      case 'assets/images/rule_0201.jpg':
        if (isEn) return 'Step 2-1: Double-tap a tab to rename it. Wrapping text in #...# hides it from display; #ねこ# switches to cat background.';
        if (isZhCn) return '说明 2-1：双击标签页可重命名。用 #...# 包裹的文字不会显示；包含 #ねこ# 会切换为猫咪背景。';
        if (isZhTw) return '說明 2-1：雙擊分頁可重新命名。以 #...# 包住的文字不會顯示；包含 #ねこ# 會切換為貓咪背景。';
        return '画像説明（その2-1）：タブをダブルタップで名前変更。#...# は非表示になり、#ねこ# で猫背景になります。';
      case 'assets/images/rule_0202.jpg':
        if (isEn) return 'Step 2-2: Tap "+" on the right of the tab bar to add a new tab via ad or purchase.';
        if (isZhCn) return '说明 2-2：点击标签栏右侧的“+”，可通过看广告或购买添加新标签页。';
        if (isZhTw) return '說明 2-2：點擊分頁列右側的「+」，可透過看廣告或購買新增分頁。';
        return '画像説明（その2-2）：タブバー右端の「+」から、広告または購入で新しいタブを追加できます。';
      case 'assets/images/rule_0203.jpg':
        if (isEn) return 'Step 2-3: Tap the column button ("Col") to switch between 2, 3, or 4 columns per tab.';
        if (isZhCn) return '说明 2-3：点击“列”按钮，可为每个标签页单独设置 2列 / 3列 / 4列。';
        if (isZhTw) return '說明 2-3：點擊「列」按鈕，可為每個分頁個別設定 2列／3列／4列。';
        return '画像説明（その2-3）：右上の「列」ボタンから、タブごとに2列・3列・4列の表示切替ができます。';
      case 'assets/images/rule_0301.jpg':
        if (isEn) return 'Step 3-1: Enter Select Delete mode, tap items to check them, and confirm deletion.';
        if (isZhCn) return '说明 3-1：进入“选择删除”模式，勾选要删除的项目后再确认删除。';
        if (isZhTw) return '說明 3-1：進入「選擇刪除」模式，勾選要刪除的項目後再確認刪除。';
        return '画像説明（その3-1）：「選択削除」で対象にチェックを入れ、確認ダイアログでまとめて削除できます。';
      case 'assets/images/rule_0401.jpg':
        if (isEn) return 'Step 4-1: Tap Record to log playback over a rolling 60-second buffer, then tap Stop.';
        if (isZhCn) return '说明 4-1：点击“录音”记录最近60秒内的播放时间轴，完成后点击“停止”。';
        if (isZhTw) return '說明 4-1：點擊「錄音」記錄最近60秒內的播放時間軸，完成後點擊「停止」。';
        return '画像説明（その4-1）：「録音」で直近60秒の再生タイムログを記録し、「停止」で切り抜きへ進みます。';
      case 'assets/images/rule_0402.jpg':
        if (isEn) return 'Step 4-2: Trim up to 15 seconds on the timeline, preview the range, choose a target tab, and save to Revival.';
        if (isZhCn) return '说明 4-2：在裁剪界面选择最长15秒的区间，试听确认后选择保存分标签页并存入回忆模式。';
        if (isZhTw) return '說明 4-2：在剪輯介面選擇最長15秒的區間，試聽確認後選擇儲存分頁並存入回憶模式。';
        return '画像説明（その4-2）：切り抜き画面で最大15秒を指定・試聴し、保存先タブを選んでリバイバル保存します。';
      case 'assets/images/rule_0501.jpg':
        if (isEn) return 'Step 5-1: Single mode automatically stops the current sound and plays only the newly tapped button.';
        if (isZhCn) return '说明 5-1：单发模式下，点击按钮会自动停止当前声音，仅单独播放刚点击的音效。';
        if (isZhTw) return '說明 5-1：單發模式下，點擊按鈕會自動停止目前聲音，僅單獨播放剛點擊的音效。';
        return '画像説明（その5-1）：単発モードでは再生中の音を自動停止し、押したボタンだけを単独再生します。';
      case 'assets/images/rule_0601.jpg':
        if (isEn) return 'Step 6-1: Multi mode layers up to 5 sounds simultaneously; tap a playing button or Stop to halt.';
        if (isZhCn) return '说明 6-1：同时模式最多可叠加播放5个声音；再次点击正在播放的按钮或点“停止”即可停止。';
        if (isZhTw) return '說明 6-1：同時模式最多可疊加播放5個聲音；再次點擊正在播放的按鈕或點「停止」即可停止。';
        return '画像説明（その6-1）：同時モードでは最大5つまで重ね再生でき、個別タップや「停止」で止められます。';
      case 'assets/images/rule_0701.jpg':
        if (isEn) return 'Step 7-1: Auto Timer (3s–120s) starts after tapping a button and cycles according to the selected pattern.';
        if (isZhCn) return '说明 7-1：自动定时器（3秒～120秒）在点击按钮后开始，并按所选模式自动切换播放。';
        if (isZhTw) return '說明 7-1：自動計時器（3秒～120秒）在點擊按鈕後開始，並依所選模式自動切換播放。';
        return '画像説明（その7-1）：自動タイマー（3〜120秒）はボタン押下後に開始し、設定間隔で自動再生します。';
      case 'assets/images/rule_0702.jpg':
        if (isEn) return 'Step 7-2: Switch between Random, Sequential, and Single Repeat (long-press for details).';
        if (isZhCn) return '说明 7-2：右侧按钮可在“随机”“巡回”“单曲循环”之间切换（长按查看说明）。';
        if (isZhTw) return '說明 7-2：右側按鈕可在「隨機」「巡迴」「單曲循環」之間切換（長按查看說明）。';
        return '画像説明（その7-2）：右側ボタンで「ランダム」「巡回」「1曲リピート」を切替（長押しで説明表示）。';
      case 'assets/images/rule_0801.jpg':
        if (isEn) return 'Step 8-1: Open SHOP to preview cat buttons (up to 3 times per item per day), then place owned items.';
        if (isZhCn) return '说明 8-1：打开 SHOP 试听猫咪按钮（每项每天最多3次），购买后即可在配置中选择使用。';
        if (isZhTw) return '說明 8-1：開啟 SHOP 試聽貓咪按鈕（每項每天最多3次），購買後即可在配置中選擇使用。';
        return '画像説明（その8-1）：SHOPで猫ボタンを試聴（1日3回まで）でき、購入後は「配置」から選べます。';
      case 'assets/images/rule_0901.jpg':
        if (isEn) return 'Step 9-1: DJ Mode supports Hold (play while pressed) and Timed overlay, including finger-slide chains.';
        if (isZhCn) return '说明 9-1：DJ 模式支持“按住播放”与“指定时间播放”，还支持滑动手指连续触发多个按钮。';
        if (isZhTw) return '說明 9-1：DJ 模式支援「按住播放」與「指定時間播放」，還支援滑動手指連續觸發多個按鈕。';
        return '画像説明（その9-1）：DJモードではホールド／指定時間再生に加え、指スライドでの連続演奏も可能です。';
      case 'assets/images/rule_1001.jpg':
        if (isEn) return 'Step 10-1: Revival Mode displays saved 15-second clips across dedicated Revival tabs (up to 12 tabs, 12 clips each).';
        if (isZhCn) return '说明 10-1：回忆模式展示已保存的15秒片段，支持多个回忆分标签页（最多12个分标签页，每个最多12条）。';
        if (isZhTw) return '說明 10-1：回憶模式展示已儲存的15秒片段，支援多個回憶分頁（最多12個分頁，每個最多12則）。';
        return '画像説明（その10-1）：リバイバルモードでは保存した15秒クリップを専用タブで再生・管理できます。';
      default:
        return guideImageFallbackCaption(rule, pageIndex);
    }
  }

  String guideImageFallbackCaption(GuideRuleItem rule, int pageIndex) {
    if (isEn) return '${rule.title} — Image ${pageIndex + 1}';
    if (isZhCn) return '${rule.title} — 图片 ${pageIndex + 1}';
    if (isZhTw) return '${rule.title} — 圖片 ${pageIndex + 1}';
    return '${rule.title}（${pageIndex + 1}枚目）';
  }

  GuideRuleItem localizedRule(GuideRuleItem rule) {
    if (isJa) return rule;
    switch (rule.number) {
      case 1:
        if (isEn) {
          return GuideRuleItem(
            number: 1,
            title: '1. Registering & Configuring Buttons',
            summary: 'Place audio, costumes, range, volume, DJ & Dopagaki settings',
            body:
                '1. Registering Buttons\n'
                '・Tap "Place" on a tab to register audio from your device or owned costume buttons from SHOP.\n'
                '・Costume buttons allow volume adjustment; other audio supports title, playback range, volume, etc.\n\n'
                '2. Opening Settings\n'
                '・Double-tap the label beneath a button to open its settings.\n\n'
                '3. Range, Dopagaki & DJ Settings\n'
                '・Set start/end range; turning ON "Dopagaki (Random)" plays from random positions within the range.\n'
                '・In DJ Mode, choose "Hold" or "Timed" (up to range length).\n\n'
                '4. Reordering\n'
                '・In standard modes, long-press and drag buttons to swap positions.',
            imageAssets: rule.imageAssets,
          );
        }
        if (isZhCn) {
          return GuideRuleItem(
            number: 1,
            title: '第1项：按钮注册与设置',
            summary: '配置音源、换装、区间、音量、DJ与随机设置',
            body:
                '1. 注册按钮\n'
                '・点击标签页的“配置”，可从设备音频文件或 SHOP 已购买的换装按钮中添加。\n'
                '・换装按钮可调整音量；其他音源还可设置按钮名称、播放区间与音量等。\n\n'
                '2. 打开设置\n'
                '・双击按钮下方的名称牌即可打开设置界面。\n\n'
                '3. 区间、随机与 DJ 设置\n'
                '・可指定开始与结束位置；开启“随机播放”后会在指定区间内随机位置播放。\n'
                '・DJ 模式可选“按住播放”或“指定时间播放”。\n\n'
                '4. 调整顺序\n'
                '・在常规系模式中长按并拖动按钮即可交换位置。',
            imageAssets: rule.imageAssets,
          );
        }
        return GuideRuleItem(
          number: 1,
          title: '第1項：按鈕註冊與設定',
          summary: '配置音源、換裝、區間、音量、DJ與隨機設定',
          body:
              '1. 註冊按鈕\n'
              '・點擊分頁的「配置」，可從裝置音訊檔案或 SHOP 已購買的換裝按鈕中加入。\n'
              '・換裝按鈕可調整音量；其他音源還可設定按鈕名稱、播放區間與音量等。\n\n'
              '2. 開啟設定\n'
              '・雙擊按鈕下方的名稱牌即可開啟設定介面。\n\n'
              '3. 區間、隨機與 DJ 設定\n'
              '・可指定開始與結束位置；開啟「隨機播放」後會在指定區間內隨機位置播放。\n'
              '・DJ 模式可選「按住播放」或「指定時間播放」。\n\n'
              '4. 調整順序\n'
              '・在一般系模式中長按並拖曳按鈕即可交換位置。',
          imageAssets: rule.imageAssets,
        );
      case 2:
        if (isEn) {
          return GuideRuleItem(
            number: 2,
            title: '2. Tabs & Grid Columns',
            summary: 'Rename, add tabs, per-mode limits & column count',
            body:
                '1. Renaming Tabs\n'
                '・Double-tap a tab to open the rename dialog.\n\n'
                '2. Adding Tabs\n'
                '・Tap "+" on the right of the tab bar to add a tab via ad or purchase.\n'
                '・Revival tabs can be purchased up to 12 tabs (max 12 clips per tab).\n\n'
                '3. Per-Mode Tabs & Slots\n'
                '・Standard & DJ tabs start with 4 slots and can expand up to 20 slots.\n\n'
                '4. Columns\n'
                '・Choose 2, 3, or 4 columns from "Col"; saved per tab.',
            imageAssets: rule.imageAssets,
          );
        }
        if (isZhCn) {
          return GuideRuleItem(
            number: 2,
            title: '第2项：标签页与列数说明',
            summary: '重命名、添加标签页、各模式上限与列数显示',
            body:
                '1. 修改标签页名称\n'
                '・双击标签页可打开重命名对话框。\n\n'
                '2. 添加标签页\n'
                '・点击标签栏右侧的“+”，可通过看广告或购买添加新标签页。\n'
                '・回忆模式可购买添加新标签页（最多12个，每个最多保存12条片段）。\n\n'
                '3. 各模式槽位上限\n'
                '・常规与 DJ 标签页初始4槽位，可通过广告或购买扩充至最多20槽位。\n\n'
                '4. 列数切换\n'
                '・点击“列”可选择 2列 / 3列 / 4列，各标签页独立保存。',
            imageAssets: rule.imageAssets,
          );
        }
        return GuideRuleItem(
          number: 2,
          title: '第2項：分頁與列數說明',
          summary: '重新命名、新增分頁、各模式上限與列數顯示',
          body:
              '1. 修改分頁名稱\n'
              '・雙擊分頁可開啟重新命名對話框。\n\n'
              '2. 新增分頁\n'
              '・點擊分頁列右側的「+」，可透過看廣告或購買新增分頁。\n'
              '・回憶模式可購買新增分頁（最多12個，每個最多儲存12則片段）。\n\n'
              '3. 各模式欄位上限\n'
              '・一般與 DJ 分頁初始4欄位，可透過廣告或購買擴充至最多20欄位。\n\n'
              '4. 列數切換\n'
              '・點擊「列」可選擇 2列／3列／4列，各分頁獨立儲存。',
          imageAssets: rule.imageAssets,
        );
      case 3:
        if (isEn) {
          return GuideRuleItem(
            number: 3,
            title: '3. Select Delete',
            summary: 'Select multiple items and delete them together',
            body:
                '1. Enter Select Delete Mode\n'
                '・Tap "Select Del" to enter selection mode (tapping with none selected cancels).\n\n'
                '2. Pick Items\n'
                '・Tap buttons or Revival clips to toggle checkmarks.\n\n'
                '3. Confirm & Delete\n'
                '・Confirm in the dialog to remove selected items.',
            imageAssets: rule.imageAssets,
          );
        }
        if (isZhCn) {
          return GuideRuleItem(
            number: 3,
            title: '第3项：选择删除',
            summary: '多选项目并批量删除的步骤',
            body:
                '1. 进入选择删除模式\n'
                '・点击“选择删除”进入多选模式；未选任何项再次点击会取消。\n\n'
                '2. 选择要删除的项目\n'
                '・点击按钮或回忆片段进行勾选。\n\n'
                '3. 确认并删除\n'
                '・在确认对话框中选择“是”即可删除所选项目。',
            imageAssets: rule.imageAssets,
          );
        }
        return GuideRuleItem(
          number: 3,
          title: '第3項：選擇刪除',
          summary: '多選項目並批次刪除的步驟',
          body:
              '1. 進入選擇刪除模式\n'
              '・點擊「選擇刪除」進入多選模式；未選任何項再次點擊會取消。\n\n'
              '2. 選擇要刪除的項目\n'
              '・點擊按鈕或回憶片段進行勾選。\n\n'
              '3. 確認並刪除\n'
              '・在確認對話框中選擇「是」即可刪除所選項目。',
          imageAssets: rule.imageAssets,
        );
      case 4:
        if (isEn) {
          return GuideRuleItem(
            number: 4,
            title: '4. Recording & Clipping',
            summary: '60s timeline buffer, up to 15s clip & Revival save',
            body:
                '1. Record & 60s Rolling Buffer\n'
                '・Tap Record to log playback events over a rolling 60-second window, then tap Stop.\n\n'
                '2. Trim & Preview (Up to 15s)\n'
                '・Select up to 15 seconds on the timeline and preview the range.\n\n'
                '3. Save to Revival\n'
                '・Choose a target Revival tab (up to 12 clips per tab), enter an optional title, and save.',
            imageAssets: rule.imageAssets,
          );
        }
        if (isZhCn) {
          return GuideRuleItem(
            number: 4,
            title: '第4项：录音与裁剪',
            summary: '60秒时间轴记录、最长15秒裁剪试听与回忆保存',
            body:
                '1. 开始录音与60秒滚动记录\n'
                '・点击“录音”停止当前声音并开始记录播放时间轴；超过60秒时保留最近60秒记录，点击“停止”结束。\n\n'
                '2. 裁剪区间与试听\n'
                '・在裁剪界面中可从时间轴截取最长15秒的片段并试听。\n\n'
                '3. 选择分标签页并保存\n'
                '・可选目标回忆分标签页（每个最多12条，已满不可选），输入可选名称后保存至回忆模式。',
            imageAssets: rule.imageAssets,
          );
        }
        return GuideRuleItem(
          number: 4,
          title: '第4項：錄音與剪輯',
          summary: '60秒時間軸記錄、最長15秒剪輯試聽與回憶儲存',
          body:
              '1. 開始錄音與60秒滾動記錄\n'
              '・點擊「錄音」停止目前聲音並開始記錄播放時間軸；超過60秒時保留最近60秒記錄，點擊「停止」結束。\n\n'
              '2. 剪輯區間與試聽\n'
              '・在剪輯介面中可從時間軸擷取最長15秒的片段並試聽。\n\n'
              '3. 選擇分頁並儲存\n'
              '・可選目標回憶分頁（每個最多12則，已滿不可選），輸入選填名稱後儲存至回憶模式。',
          imageAssets: rule.imageAssets,
        );
      case 5:
        if (isEn) {
          return GuideRuleItem(
            number: 5,
            title: '5. Single Mode',
            summary: 'Automatically stops active sound and plays only the tapped button',
            body:
                '・Select "Single" from the top mode bar.\n'
                '・Tapping a button stops any currently playing sound and plays only that sound.',
            imageAssets: rule.imageAssets,
          );
        }
        if (isZhCn) {
          return GuideRuleItem(
            number: 5,
            title: '第5项：单发模式',
            summary: '自动停止正在播放的声音并单独播放点击的音效',
            body:
                '・从顶部模式栏选择“单发”。\n'
                '・点击按钮时会自动停止当前播放的声音，仅单独播放刚点击的音效。',
            imageAssets: rule.imageAssets,
          );
        }
        return GuideRuleItem(
          number: 5,
          title: '第5項：單發模式',
          summary: '自動停止正在播放的聲音並單獨播放點擊的音效',
          body:
              '・從頂部模式列選擇「單發」。\n'
              '・點擊按鈕時會自動停止目前播放的聲音，僅單獨播放剛點擊的音效。',
          imageAssets: rule.imageAssets,
        );
      case 6:
        if (isEn) {
          return GuideRuleItem(
            number: 6,
            title: '6. Multi Mode (Up to 5)',
            summary: 'Layer up to 5 sounds simultaneously and stop individually or all at once',
            body:
                '・Select "Multi(5)" from the top mode bar.\n'
                '・Tap multiple buttons to layer up to 5 sounds; tap a playing button or "Stop" to halt.',
            imageAssets: rule.imageAssets,
          );
        }
        if (isZhCn) {
          return GuideRuleItem(
            number: 6,
            title: '第6项：同时模式（最多5个）',
            summary: '最多叠加播放5个声音，支持单个停止或一键停止',
            body:
                '・从顶部模式栏选择“同时(5)”。\n'
                '・连续点击多个按钮可最多同时叠加播放5个声音；再次点击正在播放的按钮或点“停止”即可停止。',
            imageAssets: rule.imageAssets,
          );
        }
        return GuideRuleItem(
          number: 6,
          title: '第6項：同時模式（最多5個）',
          summary: '最多疊加播放5個聲音，支援單個停止或一鍵停止',
          body:
              '・從頂部模式列選擇「同時(5)」。\n'
              '・連續點擊多個按鈕可最多同時疊加播放5個聲音；再次點擊正在播放的按鈕或點「停止」即可停止。',
          imageAssets: rule.imageAssets,
        );
      case 7:
        if (isEn) {
          return GuideRuleItem(
            number: 7,
            title: '7. Auto Timer Mode',
            summary: 'Adjustable interval (3s–120s) with Random, Sequential & Repeat',
            body:
                '・Select "Auto Timer" and adjust interval (3s–120s); auto-play starts after tapping a button.\n'
                '・Switch patterns on the right: Random, Sequential, or Single Repeat (long-press for info).',
            imageAssets: rule.imageAssets,
          );
        }
        if (isZhCn) {
          return GuideRuleItem(
            number: 7,
            title: '第7项：自动定时器模式',
            summary: '调节间隔（3～120秒）并支持随机、巡回、单曲循环',
            body:
                '・选择“自动定时器”并调节间隔（3秒～120秒），点击按钮后开始自动播放。\n'
                '・右侧按钮可切换“随机”“巡回”“单曲循环”（长按查看说明）。',
            imageAssets: rule.imageAssets,
          );
        }
        return GuideRuleItem(
          number: 7,
          title: '第7項：自動計時器模式',
          summary: '調整間隔（3～120秒）並支援隨機、巡迴、單曲循環',
          body:
              '・選擇「自動計時器」並調整間隔（3秒～120秒），點擊按鈕後開始自動播放。\n'
              '・右側按鈕可切換「隨機」「巡迴」「單曲循環」（長按查看說明）。',
          imageAssets: rule.imageAssets,
        );
      case 8:
        if (isEn) {
          return GuideRuleItem(
            number: 8,
            title: '8. SHOP & Costumes',
            summary: 'Preview limit (3/day per item), purchasing & placing costumes',
            body:
                '・Open SHOP from the title screen or top bar.\n'
                '・Tap a cat button to preview (up to 3 times per item per day).\n'
                '・Select owned costumes under "Place" > "From Costumes".',
            imageAssets: rule.imageAssets,
          );
        }
        if (isZhCn) {
          return GuideRuleItem(
            number: 8,
            title: '第8项：SHOP 与换装',
            summary: '试听次数限制（每天每项3次）、购买与配置',
            body:
                '・从标题界面或顶部栏打开 SHOP。\n'
                '・点击猫咪按钮可试听，每项每天最多试听3次（次日重置）。\n'
                '・在“配置”＞“从换装选择”中可放置已购买的按钮。',
            imageAssets: rule.imageAssets,
          );
        }
        return GuideRuleItem(
          number: 8,
          title: '第8項：SHOP 與換裝',
          summary: '試聽次數限制（每天每項3次）、購買與配置',
          body:
              '・從標題介面或頂部列開啟 SHOP。\n'
              '・點擊貓咪按鈕可試聽，每項每天最多試聽3次（次日重設）。\n'
              '・在「配置」＞「從換裝選擇」中可放置已購買的按鈕。',
          imageAssets: rule.imageAssets,
        );
      case 9:
        if (isEn) {
          return GuideRuleItem(
            number: 9,
            title: '9. DJ Mode',
            summary: 'Hold play, timed overlay & sliding finger performance',
            body:
                '・Switch to "DJ Mode" from the top mode bar.\n'
                '・Supports Hold (plays while pressed), Timed overlay, and sliding across buttons.',
            imageAssets: rule.imageAssets,
          );
        }
        if (isZhCn) {
          return GuideRuleItem(
            number: 9,
            title: '第9项：DJ 模式',
            summary: '按住播放、指定时间播放与滑动连续演奏',
            body:
                '・从顶部模式栏切换到“DJ 模式”。\n'
                '・支持“按住播放”“指定时间播放”，也支持滑动手指连续触发按钮。',
            imageAssets: rule.imageAssets,
          );
        }
        return GuideRuleItem(
          number: 9,
          title: '第9項：DJ 模式',
          summary: '按住播放、指定時間播放與滑動連續演奏',
          body:
              '・從頂部模式列切換到「DJ 模式」。\n'
              '・支援「按住播放」「指定時間播放」，也支援滑動手指連續觸發按鈕。',
          imageAssets: rule.imageAssets,
        );
      case 10:
        if (isEn) {
          return GuideRuleItem(
            number: 10,
            title: '10. Revival Mode',
            summary: 'Play saved 15s clips and manage Revival tabs',
            body:
                '・Switch to "Revival" to play saved 15-second clips.\n'
                '・Tap a playing clip again to stop; add Revival tabs from "+" (up to 12 tabs, 12 clips each).',
            imageAssets: rule.imageAssets,
          );
        }
        if (isZhCn) {
          return GuideRuleItem(
            number: 10,
            title: '第10项：回忆模式',
            summary: '播放已保存的15秒片段与管理回忆分标签页',
            body:
                '・切换到“回忆”可播放已保存的15秒片段。\n'
                '・再次点击正在播放的片段可停止；点击“+”可购买添加新分标签页（最多12个，每个最多12条）。',
            imageAssets: rule.imageAssets,
          );
        }
        return GuideRuleItem(
          number: 10,
          title: '第10項：回憶模式',
          summary: '播放已儲存的15秒片段與管理回憶分頁',
          body:
              '・切換到「回憶」可播放已儲存的15秒片段。\n'
              '・再次點擊正在播放的片段可停止；點擊「+」可購買新增分頁（最多12個，每個最多12則）。',
          imageAssets: rule.imageAssets,
        );
      case 11:
      default:
        if (isEn) {
          return GuideRuleItem(
            number: 11,
            title: '11. Concert Mode',
            summary: 'Concert Mode notice (Coming soon...)',
            body: '・Concert Mode is currently under preparation (Coming soon...).',
            imageAssets: rule.imageAssets,
          );
        }
        if (isZhCn) {
          return GuideRuleItem(
            number: 11,
            title: '第11项：演唱会模式',
            summary: '演唱会模式说明（Coming soon...）',
            body: '・演唱会模式目前正在准备中（Coming soon...）。',
            imageAssets: rule.imageAssets,
          );
        }
        return GuideRuleItem(
          number: 11,
          title: '第11項：演唱會模式',
          summary: '演唱會模式說明（Coming soon...）',
          body: '・演唱會模式目前正在準備中（Coming soon...）。',
          imageAssets: rule.imageAssets,
        );
    }
  }
}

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
    final i18n = AppI18n(widget.language);
    final localizedRule = i18n.localizedRule(widget.rule);
    final images = localizedRule.imageAssets;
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
                        ? '${localizedRule.title}${i18n.pageCounter(_pageIndex + 1, totalPages)}'
                        : localizedRule.title,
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
                  tooltip: i18n.close,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Colors.white12),
          Flexible(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (hasImages) ...[
                      Image.asset(
                        images[_pageIndex],
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 48),
                          child: Text(
                            i18n.imagePreparing,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1D1D2E),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Text(
                          i18n.guideImageCaption(localizedRule, _pageIndex),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.5,
                            color: Color(0xFF00F0FF),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ] else
                      Padding(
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
                              i18n.imagePreparing,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white70,
                              ),
                            ),
                          ],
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
                    label: Text(i18n.back),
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
                      _pageIndex < totalPages - 1 ? i18n.proceed : i18n.doneClose,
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
    final i18n = AppI18n(language);
    final localizedRule = i18n.localizedRule(rule);
    final hasImages = localizedRule.imageAssets.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A10),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12121D),
        title: Text(
          localizedRule.title,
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
                    localizedRule.body,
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
                        i18n.imagePreparing,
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
                              rule: localizedRule,
                              language: language,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(
                        hasImages
                            ? i18n.viewImagesButton(localizedRule.imageAssets.length)
                            : '${i18n.viewImagesButton(0)} (${i18n.imagePreparing})',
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
    final i18n = AppI18n(language);
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A10),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12121D),
        title: Text(
          i18n.guideListTitle,
          style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          itemCount: kGuideRules.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final rule = i18n.localizedRule(kGuideRules[index]);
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
    _sharedController.addListener(_onControllerChange);
    unawaited(_initApp());
  }

  void _onControllerChange() {
    if (mounted) setState(() {});
  }

  Future<void> _initApp() async {
    await _sharedController.init();
    if (mounted) {
      setState(() => _initialized = true);
    }
  }

  @override
  void dispose() {
    _sharedController.removeListener(_onControllerChange);
    _sharedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final i18n = AppI18n(_sharedController.language);
    return MaterialApp(
      title: i18n.appTitle,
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

  String _precautionImageCaption(AppI18n i18n, int idx) {
    if (idx == 0) {
      if (i18n.isEn) return 'Page 1/2: Try free ads first; 48h Google Play refund & per-tab purchases.';
      if (i18n.isZhCn) return '第1/2页：建议先看广告免费体验；48小时内误购可在 Google Play 申请退款，分标签页独立购买。';
      if (i18n.isZhTw) return '第1/2頁：建議先看廣告免費體驗；48小時內誤購可在 Google Play 申請退款，分頁獨立購買。';
      return '画像説明（1/2）：まずは広告で遊べること、48時間以内の誤購入返金やタブ個別購入の案内です。';
    } else {
      if (i18n.isEn) return 'Page 2/2: No separate account needed; local clips/layouts are not auto-restored on reinstall.';
      if (i18n.isZhCn) return '第2/2页：无需单独注册账号；本地录音与布局在重装或换机时不会自动恢复，请注意音量。';
      if (i18n.isZhTw) return '第2/2頁：無需註冊帳號；本機錄音與配置在重裝或換機時不會自動還原，請留意音量。';
      return '画像説明（2/2）：アカウント不要、ローカルデータの引き継ぎ注意、大音量へのご注意の案内です。';
    }
  }

  @override
  Widget build(BuildContext context) {
    final i18n = AppI18n(widget.language);
    final totalPages = _imagePaths.length;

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
                    '${i18n.precautionsViewerTitle}${i18n.pageCounter(_pageIndex + 1, totalPages)}',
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
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      _imagePaths[_pageIndex],
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Image.asset(
                        _fallbackPaths[_pageIndex],
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 48),
                          child: Text(
                            i18n.imageLoadFailed,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1D1D2E),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Text(
                        _precautionImageCaption(i18n, _pageIndex),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.45,
                          color: Color(0xFFFFD54F),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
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
                  label: Text(i18n.back),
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
                    _pageIndex < totalPages - 1 ? i18n.next : i18n.confirm,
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
    final i18n = AppI18n(language);
    final sections = i18n.isJa
        ? const [
            (
              '1. 誤タップ返金（48時間以内）について',
              'Google Play の規定により、誤操作や意図しない購入の場合、購入から48時間以内であれば Google Play ストアの注文履歴・ヘルプからユーザー様ご自身で返金リクエストが可能です。\n'
                  '48時間を超えると自動返金の対象外となる場合があります。購入前の確認画面を必ずご確認ください。',
            ),
            (
              '2. タブ購入はモード・タブごとに個別です',
              '本アプリは「通常系モード（単発・同時・タイマー）」「DJモード」「リバイバルモード」でタブが完全に分かれています。\n'
                  '・別モード・別タブへの枠や購入の引き継ぎはありません。\n'
                  '・枠拡張やタブ追加は各モード・タブごとに個別購入（または広告視聴）が必要となります。',
            ),
            (
              '3. アカウント登録不要（Googleアカウント前提）',
              'アプリ独自の会員登録やログインは一切不要です。\n'
                  'Google Play アカウントを通じて安全に課金や購入管理が行われますので、アプリ起動後すぐにご利用いただけます。',
            ),
            (
              '4. 再DL・機種変時の購入履歴とローカルデータ',
              'ストアでの購入履歴は同じ Google アカウントで復元可能です。\n'
                  '※ただし端末内に保存された録音クリップやボタン配置などのローカルデータは、アプリの再インストールや機種変更時に自動復元されません。',
            ),
            (
              '5. 大音量再生にご注意',
              '端末のメディア音量設定や登録した音源ファイルの音量レベルにより、突然大音量で音声が流れる可能性があります。\n'
                  'イヤホン使用時や周囲の環境に合わせ、事前に端末の音量を下げてご確認ください。',
            ),
          ]
        : i18n.precautionSections;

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
              i18n.precautionsTitle,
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
                          i18n.adRecommendedTitle,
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
                    i18n.adRecommendedBody,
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
              _buildSection(title: sec.$1, body: sec.$2),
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
            i18n.viewImagesTwoButton(),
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
            i18n.confirm,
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
  static bool _startupPrecautionsShownThisSession = false;

  bool _navigated = false;
  bool _shopOpen = false;
  bool _guideOpen = false;
  bool _precautionsOpen = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerUpdated);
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

  void _onControllerUpdated() {
    if (mounted) setState(() {});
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
          language: widget.controller.language,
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
          language: widget.controller.language,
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
          language: widget.controller.language,
          onEnsureSplashBgm: () => unawaited(_startSplashBgm()),
        ),
      ),
    );
    _guideOpen = false;
    if (!_navigated && !_shopOpen && mounted) {
      await _startSplashBgm();
    }
  }

  Future<void> _showLanguagePickerDialog() async {
    final i18n = AppI18n(widget.controller.language);
    final chosen = await showDialog<AppLanguage>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: const Color(0xFF151522),
        title: Text(i18n.languageLabel),
        children: AppLanguage.values
            .map(
              (lang) => SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, lang),
                child: Row(
                  children: [
                    Text(
                      lang.displayName,
                      style: const TextStyle(fontSize: 15),
                    ),
                    const Spacer(),
                    if (widget.controller.language == lang)
                      const Icon(Icons.check, color: Color(0xFF00F0FF)),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
    if (chosen != null) {
      await widget.controller.setLanguage(chosen);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerUpdated);
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_bgmPlayer.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final i18n = AppI18n(widget.controller.language);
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
                  Positioned(
                    top: 10,
                    right: 12,
                    child: Material(
                      color: const Color(0xFF141422).withOpacity(0.94),
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: _showLanguagePickerDialog,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: const Color(0xFF00F0FF),
                              width: 1.3,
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
                              const SizedBox(width: 5),
                              Text(
                                widget.controller.language.displayName,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                size: 16,
                                color: Color(0xFFFFD54F),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                i18n.mustReadBadge,
                                style: const TextStyle(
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
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => PopScope(
      canPop: false,
      child: StatefulBuilder(
        builder: (sCtx, setLocal) {
          final i18n = AppI18n(controller.language);
          final animalTabs = controller.shopAnimalTabs;
          final voiceItems = controller.shopItemsForAnimal(
            selectedAnimal,
            category: CostumeCategory.voice,
          );
          final songItems = controller.shopItemsForAnimal(
            selectedAnimal,
            category: CostumeCategory.song,
          );

          String remainText(int remain) {
            if (i18n.isEn) return '$remain/3 left';
            if (i18n.isZhCn) return '剩$remain/3次';
            if (i18n.isZhTw) return '剩$remain/3次';
            return '残$remain/3回';
          }

          Widget buildShopCard(CostumeItemModel item) {
            final owned = controller.isCostumeOwned(item.id);
            final remainPreview = controller.remainingPreviewCount(item.id);
            final isPlayingThis = controller.previewingItemId == item.id;
            final activeAsset = item.category == CostumeCategory.song
                ? 'assets/images/button_red_active_cat2.gif'
                : 'assets/images/button_red_active_cat.gif';
            final canPreview = remainPreview > 0;
            final itemTitle = item.localizedTitle(controller.language);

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
                    itemTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    remainText(remainPreview),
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
                                    title: Text(
                                      i18n.isEn
                                          ? 'Confirm Purchase'
                                          : (i18n.isZhCn ? '购买确认' : (i18n.isZhTw ? '購買確認' : '購入確認')),
                                    ),
                                    content: Text(
                                      '$itemTitle\n¥${item.priceYen}',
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
                                        child: Text(i18n.cancel),
                                      ),
                                      FilledButton(
                                        style: FilledButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFFF2A85),
                                        ),
                                        onPressed: () =>
                                            Navigator.pop(confirmCtx, true),
                                        child: Text(
                                          i18n.isEn
                                              ? 'Buy'
                                              : (i18n.isZhCn ? '购买' : (i18n.isZhTw ? '購買' : '購入する')),
                                        ),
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
                        owned
                            ? (i18n.isEn
                                ? 'Owned'
                                : (i18n.isZhCn ? '已拥有' : (i18n.isZhTw ? '已擁有' : '所持済')))
                            : '￥0',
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
            title: Text(
              i18n.isEn
                  ? 'Costume SHOP (Tap cat to preview)'
                  : (i18n.isZhCn
                      ? '换装 SHOP（点击猫咪试听）'
                      : (i18n.isZhTw ? '換裝 SHOP（點擊貓咪試聽）' : '着せ替え SHOP（猫ボタンタップで試聴）')),
            ),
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
                          buildThreeColumnSection('VOICE', voiceItems),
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
              FilledButton(
                onPressed: () async {
                  await controller.stopPreviewPlayback();
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(i18n.close),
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

  AppI18n get _i18n => AppI18n(controller.language);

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
    final i18n = _i18n;
    switch (mode) {
      case PlayMode.single:
        return i18n.isEn ? 'Single' : (i18n.isZhCn ? '单发' : (i18n.isZhTw ? '單發' : '単発切替'));
      case PlayMode.multi:
        return i18n.isEn ? 'Multi(5)' : (i18n.isZhCn ? '同时(5)' : (i18n.isZhTw ? '同時(5)' : '同時(5)'));
      case PlayMode.autoTimer:
        return i18n.isEn ? 'Auto Timer' : (i18n.isZhCn ? '自动定时' : (i18n.isZhTw ? '自動定時' : '自動タイマー'));
      case PlayMode.dj:
        return i18n.isEn ? 'DJ Mode' : (i18n.isZhCn ? 'DJ模式' : (i18n.isZhTw ? 'DJ模式' : 'DJモード'));
      case PlayMode.revival:
        return i18n.isEn ? 'Revival' : (i18n.isZhCn ? '回忆' : (i18n.isZhTw ? '回憶' : 'リバイバル'));
      case PlayMode.concert:
        return i18n.isEn ? 'Concert' : (i18n.isZhCn ? '演唱会' : (i18n.isZhTw ? '演唱會' : 'コンサート'));
    }
  }

  String _modeDescription(PlayMode mode) {
    final i18n = _i18n;
    switch (mode) {
      case PlayMode.single:
        if (i18n.isEn) return 'Stops any currently playing sound and plays only the tapped button.';
        if (i18n.isZhCn) return '点击按钮时自动停止当前播放的声音，仅单独播放刚点击的音效。';
        if (i18n.isZhTw) return '點擊按鈕時自動停止目前播放的聲音，僅單獨播放剛點擊的音效。';
        return 'ボタンをタップすると、現在再生中の音を自動で停止し、新しくタップした音だけを単独で再生します。';
      case PlayMode.multi:
        if (i18n.isEn) return 'Layers up to 5 sounds at the same time.';
        if (i18n.isZhCn) return '最多可同时叠加播放5个声音，适合组合音效或语音。';
        if (i18n.isZhTw) return '最多可同時疊加播放5個聲音，適合組合音效或語音。';
        return '最大5つまでの音声を同時に重ねて再生できます。複数のSEやボイスを組み合わせて鳴らしたい時に最適です。';
      case PlayMode.autoTimer:
        if (i18n.isEn) return 'Auto-plays at the set interval (3s–120s). Switch Random, Sequential, or Single Repeat on the right.';
        if (i18n.isZhCn) return '按设定间隔（3秒～120秒）自动播放，右侧可切换“随机”“巡回”“单曲循环”。';
        if (i18n.isZhTw) return '依設定間隔（3秒～120秒）自動播放，右側可切換「隨機」「巡迴」「單曲循環」。';
        return '設定した間隔（3秒〜120秒）ごとに自動再生を行います。右のボタンで「ランダム」「巡回」「1曲リピート」を切り替えられます（長押しで説明）。';
      case PlayMode.dj:
        if (i18n.isEn) return 'Play while held or play for a set duration with overlapping/slide DJ controls.';
        if (i18n.isZhCn) return '支持按住播放与指定时间叠加播放的 DJ 演奏模式。';
        if (i18n.isZhTw) return '支援按住播放與指定時間疊加播放的 DJ 演奏模式。';
        return '押している間だけ鳴るホールド再生と、タッチ後に指定時間ぶん独立して重ね再生できるDJボタンで演奏できるモードです。';
      case PlayMode.revival:
        if (i18n.isEn) return 'Plays saved clips recorded and trimmed from your playback timeline.';
        if (i18n.isZhCn) return '展示并播放应用内录音并裁剪保存的音频片段。';
        if (i18n.isZhTw) return '展示並播放應用程式內錄音並剪輯儲存的音訊片段。';
        return 'アプリ内で録音（再生履歴・区間記録）して切り抜いた音声を展示・再生する特別モードです。';
      case PlayMode.concert:
        return '𝙲𝚘𝚖𝚒𝚗𝚐 𝚜𝚘𝚘𝚗...';
    }
  }

  String _autoTimerPatternLabel(AutoTimerPattern pattern) {
    final i18n = _i18n;
    switch (pattern) {
      case AutoTimerPattern.random:
        return i18n.isEn ? 'Random' : (i18n.isZhCn ? '随机' : (i18n.isZhTw ? '隨機' : 'ランダム'));
      case AutoTimerPattern.sequential:
        return i18n.isEn ? 'Seq' : (i18n.isZhCn ? '巡回' : (i18n.isZhTw ? '巡迴' : '巡回'));
      case AutoTimerPattern.singleRepeat:
        return i18n.isEn ? 'Repeat 1' : (i18n.isZhCn ? '单曲循环' : (i18n.isZhTw ? '單曲循環' : '1曲リピート'));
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
    final i18n = _i18n;
    switch (pattern) {
      case AutoTimerPattern.random:
        if (i18n.isEn) return 'Random: Picks randomly from the current tab without repeating the same button twice in a row.';
        if (i18n.isZhCn) return '随机：从当前标签页随机自动播放，尽量避免连续两次选中同一按钮。';
        if (i18n.isZhTw) return '隨機：從目前分頁隨機自動播放，盡量避免連續兩次選中同一按鈕。';
        return 'ランダム：現在のタブ内のボタンからランダムで自動再生します。2度続けて同じボタンにならないように選びます。';
      case AutoTimerPattern.sequential:
        if (i18n.isEn) return 'Sequential: Plays buttons in order and loops back to the start.';
        if (i18n.isZhCn) return '巡回：按顺序播放当前标签页的按钮，到达末尾后返回开头。';
        if (i18n.isZhTw) return '巡迴：依順序播放目前分頁的按鈕，到達結尾後返回開頭。';
        return '巡回：現在のタブ内のボタンを順番に再生し、最後までいったら先頭へ戻ります。';
      case AutoTimerPattern.singleRepeat:
        if (i18n.isEn) return 'Single Repeat: Repeats the most recently tapped button.';
        if (i18n.isZhCn) return '单曲循环：重复自动播放刚点击（或选中）的单个按钮。';
        if (i18n.isZhTw) return '單曲循環：重複自動播放剛點擊（或選中）的單一按鈕。';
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
    final i18n = _i18n;
    final count = controller.selectedDeleteCount;
    if (count == 0) {
      final abort = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: const Color(0xFF151522),
            title: Text(
              i18n.isEn ? 'Select Delete' : (i18n.isZhCn ? '选择删除确认' : (i18n.isZhTw ? '選擇刪除確認' : '選択削除の確認')),
            ),
            content: Text(
              i18n.isEn ? 'Cancel select delete?' : (i18n.isZhCn ? '要中止选择删除吗？' : (i18n.isZhTw ? '要中止選擇刪除嗎？' : '選択削除を中止しますか？')),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(i18n.no),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(i18n.yes),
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
            title: Text(
              i18n.isEn ? 'Confirm Delete' : (i18n.isZhCn ? '选择删除确认' : (i18n.isZhTw ? '選擇刪除確認' : '選択削除の確認')),
            ),
            content: Text(
              i18n.isEn
                  ? 'Delete $count selected item(s)?'
                  : (i18n.isZhCn ? '要删除已选的 $count 项吗？' : (i18n.isZhTw ? '要刪除已選的 $count 項嗎？' : '選択した $count 件を削除しますか？')),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(i18n.no),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(i18n.yes),
              ),
            ],
          ),
        ),
      );
      if (confirmed == true) {
        await controller.executeSelectionDelete();
        _showBriefToast(
          i18n.isEn ? 'Deleted $count item(s)' : (i18n.isZhCn ? '已删除 $count 项' : (i18n.isZhTw ? '已刪除 $count 項' : '$count件削除しました')),
          seconds: 2,
        );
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
    final i18n = _i18n;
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
                _modeLabel(mode),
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
            child: Text(i18n.confirm),
          ),
        ],
      ),
    );
  }

  Future<void> _showAutoTimerPatternDescriptionDialog(
    AutoTimerPattern pattern,
  ) async {
    final i18n = _i18n;
    final note = i18n.isEn
        ? '\n\n※ Switching stops current playback and applies from the next tapped button.'
        : (i18n.isZhCn
            ? '\n\n※ 切换时会停止当前播放的声音，并从下次点击按钮开始生效。'
            : (i18n.isZhTw
                ? '\n\n※ 切換時會停止目前播放的聲音，並從下次點擊按鈕開始生效。'
                : '\n\n※ 切り替えを押すと再生中の音は止まり、そのあと押したボタンから適用されます。'));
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
                '${_modeLabel(PlayMode.autoTimer)}: ${_autoTimerPatternLabel(pattern)}',
                style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          '${_autoTimerPatternDescription(pattern)}$note',
          style: const TextStyle(fontSize: 13, height: 1.6, color: Colors.white70),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF00F0FF),
              foregroundColor: Colors.black,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: Text(i18n.confirm, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _showAppGuideDialog() async {
    if (!await _handleSelectionDeleteOnScreenSwitch()) {
      return;
    }
    final i18n = _i18n;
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
                      ? i18n.guideDialogTitle
                      : i18n.localizedRule(selectedRule!).title,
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
                  i18n.backToTitle,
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
                    itemCount: kGuideRules.length,
                    separatorBuilder: (_, __) => const Divider(
                      height: 8,
                      color: Colors.white12,
                    ),
                    itemBuilder: (_, idx) {
                      final rule = i18n.localizedRule(kGuideRules[idx]);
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
                      i18n.localizedRule(selectedRule!).body,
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
                label: Text(i18n.back),
              )
            else
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => GuideRuleListPage(
                        language: controller.language,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.menu_book, size: 16),
                label: Text(i18n.detailGuideButton),
              ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF00F0FF),
                foregroundColor: Colors.black,
              ),
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                i18n.close,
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
      _showBriefToast(
        _i18n.isEn ? 'In select delete mode.' : (_i18n.isZhCn ? '正在选择删除中。' : (_i18n.isZhTw ? '正在選擇刪除中。' : '選択削除中です。')),
        seconds: 2,
      );
      return;
    }
    final i18n = _i18n;
    final nameCtrl = TextEditingController(text: tab.name);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: const Color(0xFF151522),
          title: Text(
            i18n.isEn ? 'Rename Tab' : (i18n.isZhCn ? '修改标签页名称' : (i18n.isZhTw ? '修改分頁名稱' : 'タブ名を変更')),
          ),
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
              Text(
                i18n.isEn
                    ? '※ Text wrapped in #...# is hidden; #ねこ# switches to cat background.'
                    : (i18n.isZhCn
                        ? '※ 用 #...# 包裹的文字不会显示；包含 #ねこ# 会切换为猫咪背景。'
                        : (i18n.isZhTw
                            ? '※ 以 #...# 包住的文字不會顯示；包含 #ねこ# 會切換為貓咪背景。'
                            : '※ #...# で囲んだ文字は表示から消えます。\n※ #ねこ# を含めると背景が猫背景に変わります。')),
                style: const TextStyle(fontSize: 11.5, color: Colors.white60, height: 1.4),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(i18n.cancel),
            ),
            FilledButton(
              onPressed: () {
                final raw = nameCtrl.text;
                if (raw.trim().isEmpty) return;
                controller.renameTab(tab.id, raw);
                Navigator.pop(ctx);
              },
              child: Text(
                i18n.isEn ? 'Apply' : (i18n.isZhCn ? '修改' : (i18n.isZhTw ? '修改' : '変更')),
              ),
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
    final i18n = _i18n;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: const Color(0xFF151522),
          title: Text(
            i18n.isEn ? 'Not enough button slots' : (i18n.isZhCn ? '可用按钮槽位不足' : (i18n.isZhTw ? '可用按鈕欄位不足' : '手元のボタン枠が足りません')),
          ),
          content: Text(
            i18n.isEn
                ? 'Watch a 30s ad to add 2 slots, or purchase to expand this tab to 20 slots.'
                : (i18n.isZhCn
                    ? '观看30秒广告可增加2个按钮槽位；购买可将此标签页扩充至上限20个。'
                    : (i18n.isZhTw
                        ? '觀看30秒廣告可增加2個按鈕欄位；購買可將此分頁擴充至上限20個。'
                        : '30秒広告を見るとボタン枠が2個追加されます。\n購入するとこのタブが上限20個まで拡張されます。')),
            style: const TextStyle(fontSize: 13.5, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(i18n.close),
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
              child: Text(
                i18n.isEn ? '30s Ad (+2)' : (i18n.isZhCn ? '30秒广告（+2）' : (i18n.isZhTw ? '30秒廣告（+2）' : '30秒広告（+2個）')),
              ),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await controller.grantExtraButtonsForCurrentTab(
                  fullPurchase: true,
                );
              },
              child: Text(
                i18n.isEn ? 'Buy (Max 20)' : (i18n.isZhCn ? '购买（满20个）' : (i18n.isZhTw ? '購買（滿20個）' : '購入（満20個）')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _runSimulated30SecAdDialog({
    required Future<void> Function() onCompleted,
  }) async {
    final i18n = _i18n;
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
              title: Text(
                i18n.isEn ? 'Ad Playing (Mock)' : (i18n.isZhCn ? '广告播放中（模拟）' : (i18n.isZhTw ? '廣告播放中（模擬）' : '広告再生中（モック）')),
              ),
              content: Text(
                i18n.isEn ? '${secLeft}s remaining...' : (i18n.isZhCn ? '剩余 $secLeft 秒...' : (i18n.isZhTw ? '剩餘 $secLeft 秒...' : '残り $secLeft 秒...\n（※広告SDK連携時に差し替え可能な処理です）')),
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
      _showBriefToast(
        _i18n.isEn ? 'In select delete mode.' : (_i18n.isZhCn ? '正在选择删除中。' : (_i18n.isZhTw ? '正在選擇刪除中。' : '選択削除中です。')),
        seconds: 2,
      );
      return;
    }
    final i18n = _i18n;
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
                ? (i18n.isEn ? 'Buy Revival Tab (Max 12)' : (i18n.isZhCn ? '购买回忆分标签页（最多12个）' : (i18n.isZhTw ? '購買回憶分頁（最多12個）' : 'リバイバルタブを購入（最大12個）')))
                : (isDj
                    ? (i18n.isEn ? 'Add DJ Tab' : (i18n.isZhCn ? '添加 DJ 标签页' : (i18n.isZhTw ? '新增 DJ 分頁' : 'DJ専用タブを追加')))
                    : (i18n.isEn ? 'Add Tab' : (i18n.isZhCn ? '添加新标签页' : (i18n.isZhTw ? '新增分頁' : '新しいタブを追加')))),
          ),
          content: TextField(
            controller: nameCtrl,
            autofocus: true,
            decoration: InputDecoration(
              hintText: isRevival
                  ? 'Revival ${controller.revivalLabels.length + 1}'
                  : (isDj ? 'DJ Set A' : '#ねこ#'),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(i18n.cancel),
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
                child: Text(
                  i18n.isEn ? 'Ad (4 slots)' : (i18n.isZhCn ? '广告添加（4槽）' : (i18n.isZhTw ? '廣告新增（4欄）' : '広告で追加（4個所持）')),
                ),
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
              child: Text(
                isRevival
                    ? (i18n.isEn ? 'Buy & Add' : (i18n.isZhCn ? '购买并添加' : (i18n.isZhTw ? '購買並新增' : '購入して追加')))
                    : (i18n.isEn ? 'Buy (20 slots)' : (i18n.isZhCn ? '购买添加（满20槽）' : (i18n.isZhTw ? '購買新增（滿20欄）' : '購入で追加（満20個）'))),
              ),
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

    final i18n = _i18n;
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
                          item.localizedTitle(controller.language),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          owned
                              ? (i18n.isEn ? 'Owned' : (i18n.isZhCn ? '已购买' : (i18n.isZhTw ? '已購買' : '購入済')))
                              : (i18n.isEn ? 'Locked' : (i18n.isZhCn ? '未购买' : (i18n.isZhTw ? '未購買' : '未購入'))),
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
                  Text(
                    i18n.isEn ? 'Select Costume Button' : (i18n.isZhCn ? '选择换装按钮' : (i18n.isZhTw ? '選擇換裝按鈕' : '着せ替えボタンの選択')),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    i18n.isEn
                        ? '(※) Double-tap an owned item to select.'
                        : (i18n.isZhCn ? '(※) 双击已购买项目即可选择。' : (i18n.isZhTw ? '(※) 雙擊已購買項目即可選擇。' : '(※)ダブルタップで選択出来ます。')),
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
                              i18n.isEn ? 'Owned only' : (i18n.isZhCn ? '仅显示已购买' : (i18n.isZhTw ? '僅顯示已購買' : '購入済のみ表示')),
                              style: const TextStyle(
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
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 24),
                              child: Center(
                                child: Text(
                                  i18n.isEn ? 'No owned buttons' : (i18n.isZhCn ? '没有已购买的按钮' : (i18n.isZhTw ? '沒有已購買的按鈕' : '購入済みのボタンがありません')),
                                  style: const TextStyle(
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
                  child: Text(i18n.cancel),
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
    final i18n = _i18n;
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
                    title: Text(
                      i18n.isEn ? 'Timed Play' : (i18n.isZhCn ? '指定时间播放' : (i18n.isZhTw ? '指定時間播放' : '指定時間再生')),
                    ),
                    subtitle: Text(
                      isTimed
                          ? (i18n.isEn ? 'ON: Play for set time on touch' : (i18n.isZhCn ? '开：触摸后播放指定时长' : (i18n.isZhTw ? '開：觸摸後播放指定時長' : 'ON: タッチで指定時間再生（既定値）')))
                          : (i18n.isEn ? 'OFF: Play while held' : (i18n.isZhCn ? '关：按住期间播放' : (i18n.isZhTw ? '關：按住期間播放' : 'OFF: 押している間（長押し）再生'))),
                    ),
                    value: isTimed,
                    onChanged: (v) {
                      setLocal(() => isTimed = v);
                    },
                  ),
                  const SizedBox(height: 6),
                ],
                Text(
                  i18n.isEn ? 'Volume: ${(vol * 100).round()}%' : (i18n.isZhCn ? '音量：${(vol * 100).round()}%' : (i18n.isZhTw ? '音量：${(vol * 100).round()}%' : '音量: ${(vol * 100).round()}%')),
                ),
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
                              title: Text(
                                i18n.isEn ? 'Delete Button' : (i18n.isZhCn ? '删除按钮' : (i18n.isZhTw ? '刪除按鈕' : 'ボタンの削除')),
                              ),
                              content: Text(
                                i18n.isEn ? 'Delete "$dialogTitle"?' : (i18n.isZhCn ? '要删除“$dialogTitle”吗？' : (i18n.isZhTw ? '要刪除「$dialogTitle」嗎？' : '「$dialogTitle」を削除しますか？')),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(cCtx, false),
                                  child: Text(i18n.cancel),
                                ),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.redAccent,
                                  ),
                                  onPressed: () => Navigator.pop(cCtx, true),
                                  child: Text(
                                    i18n.isEn ? 'Delete' : (i18n.isZhCn ? '删除' : (i18n.isZhTw ? '刪除' : '削除する')),
                                  ),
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
                      label: Text(
                        i18n.isEn ? 'Delete This Button' : (i18n.isZhCn ? '删除此按钮' : (i18n.isZhTw ? '刪除此按鈕' : 'このボタンを削除')),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, 'cancel'),
                child: Text(i18n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, 'save'),
                child: Text(i18n.save),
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
      _showBriefToast(
        _i18n.isEn ? 'In select delete mode.' : (_i18n.isZhCn ? '正在选择删除中。' : (_i18n.isZhTw ? '正在選擇刪除中。' : '選択削除中です。')),
        seconds: 2,
      );
      return;
    }
    final lbl = controller.currentLabel;
    if (lbl.remainingButtons <= 0) {
      await _showAdOrPurchaseButtonsDialog();
      return;
    }

    final i18n = _i18n;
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
              i18n.isEn ? 'Choose Source' : (i18n.isZhCn ? '选择按钮来源' : (i18n.isZhTw ? '選擇按鈕來源' : 'ボタン登録方法を選択')),
              textAlign: TextAlign.center,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  i18n.isEn
                      ? 'Pick an audio file from your device or choose an owned costume.'
                      : (i18n.isZhCn ? '请选择设备中的音源，或选择已购买的换装按钮。' : (i18n.isZhTw ? '請選擇裝置中的音源，或選擇已購買的換裝按鈕。' : '端末の音源を選ぶか、購入済みの着せ替えボタンを選んでください。')),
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
                      i18n.isEn ? 'From Device' : (i18n.isZhCn ? '从设备选择' : (i18n.isZhTw ? '從裝置選擇' : '端末から選ぶ')),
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
                      i18n.isEn ? 'From Costumes' : (i18n.isZhCn ? '从换装选择' : (i18n.isZhTw ? '從換裝選擇' : '着せ替えから選ぶ')),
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
                    child: Text(
                      i18n.cancel,
                      style: const TextStyle(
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
      final localizedCostumeTitle = costume.localizedTitle(controller.language);
      await _showCostumeVolumeOnlyDialog(
        dialogTitle: i18n.isEn
            ? '$localizedCostumeTitle Volume'
            : (i18n.isZhCn ? '$localizedCostumeTitle 音量设置' : (i18n.isZhTw ? '$localizedCostumeTitle 音量設定' : '$localizedCostumeTitle の音量設定')),
        filePath: candidate.filePath,
        isAsset: candidate.isAsset,
        seekMs: startMs,
        initialVolume: 1.0,
        showDjTimedSwitch: isDj,
        initialDjPlayType: DjButtonPlayType.timed,
        onSave: (vol, playType) async {
          await controller.placeButtonInCurrentLabel(
            candidate: candidate!,
            title: localizedCostumeTitle,
            dopagakiRandom: false,
            rangeStartMs: startMs,
            rangeEndMs: endMs,
            volume: vol,
            djPlayType: playType,
            djTouchDurationMs: max<int>(100, endMs - startMs),
            costumeId: costume!.id,
            normalAssetPath: costume.normalAssetPath,
            activeAssetPath: costume.activeAssetPath,
          );
        },
      );
      return;
    }

    final titleCtrl = TextEditingController(text: candidate.title);
    bool dopagakiRandom = false;
    double startMs = 0;
    double endMs = fileDurationMs.toDouble();
    double volume = 1.0;
    bool djTimedPlay = isDj;
    double djTouchDurationMs = min<double>(1500, fileDurationMs.toDouble());
    Timer? previewDebounce;

    void scheduleRangePreview(int seekTargetMs, double vol) {
      previewDebounce?.cancel();
      previewDebounce = Timer(const Duration(milliseconds: 120), () {
        controller.previewAudio(
          filePath: candidate!.filePath,
          isAsset: candidate.isAsset,
          seekMs: seekTargetMs,
          volume: vol,
          durationMs: 2500,
        );
      });
    }

    scheduleRangePreview(0, volume);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: StatefulBuilder(
          builder: (sCtx, setLocal) {
            final safeMaxMs = max<double>(500, fileDurationMs.toDouble());
            final currentStart = startMs.clamp(0.0, safeMaxMs - 200.0);
            final currentEnd = endMs.clamp(currentStart + 200.0, safeMaxMs);
            final maxTouchMs = max<double>(100.0, currentEnd - currentStart);
            final currentTouchMs = djTouchDurationMs.clamp(100.0, maxTouchMs);

            return AlertDialog(
              backgroundColor: const Color(0xFF151522),
              title: Text(
                i18n.isEn ? 'Button Settings' : (i18n.isZhCn ? '按钮设置' : (i18n.isZhTw ? '按鈕設定' : 'ボタン設定')),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        labelText: i18n.isEn ? 'Button Name' : (i18n.isZhCn ? '按钮名称' : (i18n.isZhTw ? '按鈕名稱' : 'ボタン名')),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (!isDj)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          i18n.isEn ? 'Random Start' : (i18n.isZhCn ? '随机起点播放' : (i18n.isZhTw ? '隨機起點播放' : 'ドパガキ機能（ランダム再生）')),
                        ),
                        value: dopagakiRandom,
                        onChanged: (v) => setLocal(() => dopagakiRandom = v),
                      ),
                    if (isDj) ...[
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          i18n.isEn ? 'Timed Play' : (i18n.isZhCn ? '指定时间播放' : (i18n.isZhTw ? '指定時間播放' : '指定時間再生')),
                        ),
                        subtitle: Text(
                          djTimedPlay
                              ? (i18n.isEn ? 'ON: Play for set time on touch' : (i18n.isZhCn ? '开：触摸后播放指定时长' : (i18n.isZhTw ? '開：觸摸後播放指定時長' : 'ON: タッチで指定時間再生（既定値）')))
                              : (i18n.isEn ? 'OFF: Play while held' : (i18n.isZhCn ? '关：按住期间播放' : (i18n.isZhTw ? '關：按住期間播放' : 'OFF: 押している間（長押し）再生'))),
                        ),
                        value: djTimedPlay,
                        onChanged: (v) => setLocal(() => djTimedPlay = v),
                      ),
                      if (djTimedPlay) ...[
                        Text(
                          '${(currentTouchMs / 1000).toStringAsFixed(1)}s',
                        ),
                        Slider(
                          min: 100.0,
                          max: maxTouchMs,
                          value: currentTouchMs,
                          onChanged: (v) {
                            setLocal(() => djTouchDurationMs = v);
                            scheduleRangePreview(currentStart.round(), volume);
                          },
                        ),
                      ],
                    ],
                    const SizedBox(height: 8),
                    Text(
                      'Start: ${(currentStart / 1000).toStringAsFixed(1)}s / End: ${(currentEnd / 1000).toStringAsFixed(1)}s',
                    ),
                    RangeSlider(
                      min: 0.0,
                      max: safeMaxMs,
                      values: RangeValues(currentStart, currentEnd),
                      onChanged: (values) {
                        final prevStart = currentStart.round();
                        final prevEnd = currentEnd.round();
                        final nextStart = values.start.clamp(0.0, safeMaxMs - 200.0);
                        final nextEnd = values.end.clamp(nextStart + 200.0, safeMaxMs);
                        setLocal(() {
                          startMs = nextStart;
                          endMs = nextEnd;
                          if (djTouchDurationMs > nextEnd - nextStart) {
                            djTouchDurationMs = max<double>(100.0, nextEnd - nextStart);
                          }
                        });
                        if (nextStart.round() != prevStart) {
                          scheduleRangePreview(nextStart.round(), volume);
                        } else if (nextEnd.round() != prevEnd) {
                          scheduleRangePreview(max<int>(0, nextEnd.round() - 1200), volume);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    Text('${(volume * 100).round()}%'),
                    Slider(
                      min: 0.0,
                      max: 1.0,
                      value: volume,
                      onChanged: (v) {
                        setLocal(() => volume = v);
                        scheduleRangePreview(currentStart.round(), volume);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    previewDebounce?.cancel();
                    controller.stopPreviewPlayback();
                    Navigator.pop(ctx);
                  },
                  child: Text(i18n.cancel),
                ),
                FilledButton(
                  onPressed: () async {
                    previewDebounce?.cancel();
                    await controller.stopPreviewPlayback();
                    await controller.placeButtonInCurrentLabel(
                      candidate: candidate!,
                      title: titleCtrl.text,
                      dopagakiRandom: dopagakiRandom,
                      rangeStartMs: currentStart.round(),
                      rangeEndMs: currentEnd.round(),
                      volume: volume,
                      djPlayType: djTimedPlay
                          ? DjButtonPlayType.timed
                          : DjButtonPlayType.hold,
                      djTouchDurationMs: currentTouchMs.round(),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Text(i18n.save),
                ),
              ],
            );
          },
        ),
      ),
    );

    previewDebounce?.cancel();
    await controller.stopPreviewPlayback();
  }

  Future<void> _showEditButtonDialog(SoundButtonModel button) async {
    if (controller.isSelectionDeleteMode) {
      _showBriefToast(
        _i18n.isEn ? 'In select delete mode.' : (_i18n.isZhCn ? '正在选择删除中。' : (_i18n.isZhTw ? '正在選擇刪除中。' : '選択削除中です。')),
        seconds: 2,
      );
      return;
    }
    await controller.stopAllPlayback();
    if (!mounted) return;

    final i18n = _i18n;
    final isDj = controller.currentMode == PlayMode.dj;
    if (button.isCostumeLocked) {
      await _showCostumeVolumeOnlyDialog(
        dialogTitle: button.title,
        filePath: button.filePath,
        isAsset: button.isAsset,
        seekMs: button.rangeStartMs,
        initialVolume: button.volume,
        showDjTimedSwitch: isDj,
        initialDjPlayType: button.djPlayType,
        onSave: (vol, playType) async {
          controller.updateButtonSettings(
            button.id,
            title: button.title,
            dopagakiRandom: false,
            rangeStartMs: button.rangeStartMs,
            rangeEndMs: button.rangeEndMs,
            volume: vol,
            djPlayType: playType,
            djTouchDurationMs: button.djTouchDurationMs,
          );
        },
        onDelete: () async {
          await controller.deleteButton(button.id);
        },
      );
      return;
    }

    final titleCtrl = TextEditingController(text: button.title);
    bool dopagakiRandom = button.dopagakiRandom;
    final int fileDurationMs = _resolveFileDurationMs(
      candidateDurationMs: button.durationMs,
      rangeEndMs: button.rangeEndMs,
    );
    final safeMaxMs = max<double>(500, fileDurationMs.toDouble());
    double startMs = button.rangeStartMs.toDouble().clamp(0.0, safeMaxMs - 200.0);
    double endMs = (button.rangeEndMs ?? fileDurationMs)
        .toDouble()
        .clamp(startMs + 200.0, safeMaxMs);
    double volume = button.volume.clamp(0.0, 1.0);
    bool djTimedPlay = button.djPlayType == DjButtonPlayType.timed;
    double djTouchDurationMs = button.djTouchDurationMs
        .toDouble()
        .clamp(100.0, max<double>(100.0, endMs - startMs));
    Timer? previewDebounce;

    void scheduleRangePreview(int seekTargetMs, double vol) {
      previewDebounce?.cancel();
      previewDebounce = Timer(const Duration(milliseconds: 120), () {
        controller.previewAudio(
          filePath: button.filePath,
          isAsset: button.isAsset,
          seekMs: seekTargetMs,
          volume: vol,
          durationMs: 2500,
        );
      });
    }

    scheduleRangePreview(startMs.round(), volume);

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: StatefulBuilder(
          builder: (sCtx, setLocal) {
            final currentStart = startMs.clamp(0.0, safeMaxMs - 200.0);
            final currentEnd = endMs.clamp(currentStart + 200.0, safeMaxMs);
            final maxTouchMs = max<double>(100.0, currentEnd - currentStart);
            final currentTouchMs = djTouchDurationMs.clamp(100.0, maxTouchMs);

            return AlertDialog(
              backgroundColor: const Color(0xFF151522),
              title: Text(
                i18n.isEn ? 'Edit Button' : (i18n.isZhCn ? '编辑按钮' : (i18n.isZhTw ? '編輯按鈕' : 'ボタン編集')),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        labelText: i18n.isEn ? 'Button Name' : (i18n.isZhCn ? '按钮名称' : (i18n.isZhTw ? '按鈕名稱' : 'ボタン名')),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (!isDj)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          i18n.isEn ? 'Random Start' : (i18n.isZhCn ? '随机起点播放' : (i18n.isZhTw ? '隨機起點播放' : 'ドパガキ機能（ランダム再生）')),
                        ),
                        value: dopagakiRandom,
                        onChanged: (v) => setLocal(() => dopagakiRandom = v),
                      ),
                    if (isDj) ...[
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          i18n.isEn ? 'Timed Play' : (i18n.isZhCn ? '指定时间播放' : (i18n.isZhTw ? '指定時間播放' : '指定時間再生')),
                        ),
                        subtitle: Text(
                          djTimedPlay
                              ? (i18n.isEn ? 'ON: Play for set time on touch' : (i18n.isZhCn ? '开：触摸后播放指定时长' : (i18n.isZhTw ? '開：觸摸後播放指定時長' : 'ON: タッチで指定時間再生（既定値）')))
                              : (i18n.isEn ? 'OFF: Play while held' : (i18n.isZhCn ? '关：按住期间播放' : (i18n.isZhTw ? '關：按住期間播放' : 'OFF: 押している間（長押し）再生'))),
                        ),
                        value: djTimedPlay,
                        onChanged: (v) => setLocal(() => djTimedPlay = v),
                      ),
                      if (djTimedPlay) ...[
                        Text('${(currentTouchMs / 1000).toStringAsFixed(1)}s'),
                        Slider(
                          min: 100.0,
                          max: maxTouchMs,
                          value: currentTouchMs,
                          onChanged: (v) {
                            setLocal(() => djTouchDurationMs = v);
                            scheduleRangePreview(currentStart.round(), volume);
                          },
                        ),
                      ],
                    ],
                    const SizedBox(height: 8),
                    Text(
                      'Start: ${(currentStart / 1000).toStringAsFixed(1)}s / End: ${(currentEnd / 1000).toStringAsFixed(1)}s',
                    ),
                    RangeSlider(
                      min: 0.0,
                      max: safeMaxMs,
                      values: RangeValues(currentStart, currentEnd),
                      onChanged: (values) {
                        final prevStart = currentStart.round();
                        final prevEnd = currentEnd.round();
                        final nextStart = values.start.clamp(0.0, safeMaxMs - 200.0);
                        final nextEnd = values.end.clamp(nextStart + 200.0, safeMaxMs);
                        setLocal(() {
                          startMs = nextStart;
                          endMs = nextEnd;
                          if (djTouchDurationMs > nextEnd - nextStart) {
                            djTouchDurationMs = max<double>(100.0, nextEnd - nextStart);
                          }
                        });
                        if (nextStart.round() != prevStart) {
                          scheduleRangePreview(nextStart.round(), volume);
                        } else if (nextEnd.round() != prevEnd) {
                          scheduleRangePreview(max<int>(0, nextEnd.round() - 1200), volume);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    Text('${(volume * 100).round()}%'),
                    Slider(
                      min: 0.0,
                      max: 1.0,
                      value: volume,
                      onChanged: (v) {
                        setLocal(() => volume = v);
                        scheduleRangePreview(currentStart.round(), volume);
                      },
                    ),
                    const Divider(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                        ),
                        onPressed: () async {
                          previewDebounce?.cancel();
                          await controller.stopPreviewPlayback();
                          await controller.deleteButton(button.id);
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        icon: const Icon(Icons.delete_outline),
                        label: Text(
                          i18n.isEn ? 'Delete This Button' : (i18n.isZhCn ? '删除此按钮' : (i18n.isZhTw ? '刪除此按鈕' : 'このボタンを削除')),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    previewDebounce?.cancel();
                    controller.stopPreviewPlayback();
                    Navigator.pop(ctx);
                  },
                  child: Text(i18n.cancel),
                ),
                FilledButton(
                  onPressed: () async {
                    previewDebounce?.cancel();
                    await controller.stopPreviewPlayback();
                    controller.updateButtonSettings(
                      button.id,
                      title: titleCtrl.text,
                      dopagakiRandom: dopagakiRandom,
                      rangeStartMs: currentStart.round(),
                      rangeEndMs: currentEnd.round(),
                      volume: volume,
                      djPlayType: djTimedPlay
                          ? DjButtonPlayType.timed
                          : DjButtonPlayType.hold,
                      djTouchDurationMs: currentTouchMs.round(),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Text(i18n.save),
                ),
              ],
            );
          },
        ),
      ),
    );

    previewDebounce?.cancel();
    await controller.stopPreviewPlayback();
  }

  Future<void> _showEditRevivalClipDialog(RevivalClipModel clip) async {
    if (controller.isSelectionDeleteMode) {
      _showBriefToast(
        _i18n.isEn ? 'In select delete mode.' : (_i18n.isZhCn ? '正在选择删除中。' : (_i18n.isZhTw ? '正在選擇刪除中。' : '選択削除中です。')),
        seconds: 2,
      );
      return;
    }
    await controller.stopAllPlayback();
    if (!mounted) return;

    final i18n = _i18n;
    final firstSeg = clip.segments.isNotEmpty ? clip.segments.first : null;
    await _showCostumeVolumeOnlyDialog(
      dialogTitle: clip.title,
      filePath: firstSeg?.filePath ?? '',
      isAsset: firstSeg?.isAsset ?? false,
      seekMs: firstSeg?.sourceStartMs ?? 0,
      initialVolume: clip.volume,
      onSave: (vol, _) async {
        controller.updateRevivalClip(clip.id, volume: vol);
      },
      onDelete: () async {
        await controller.deleteRevivalClip(clip.id);
      },
    );
  }

  Future<void> _showClipTrimmerDialog() async {
    final i18n = _i18n;
    if (controller.recordedEvents.isEmpty) {
      showCenterFrontNotice(
        context,
        i18n.isEn ? 'No recorded audio events.' : (i18n.isZhCn ? '没有可裁剪的录音事件。' : (i18n.isZhTw ? '沒有可剪輯的錄音事件。' : '切り抜き可能な録音イベントがありません。')),
        seconds: 2,
      );
      return;
    }

    final int totalMs = controller.totalRecordedTimelineMs;
    final int maxClipMs = MuseumController.maxClipDurationSec * 1000;
    final int initialSpanMs = min<int>(maxClipMs, max<int>(500, totalMs));
    final int initialStartMs = max<int>(0, totalMs - initialSpanMs);

    double clipStartMs = initialStartMs.toDouble();
    double clipEndMs = min<int>(totalMs, initialStartMs + initialSpanMs).toDouble();
    final nameCtrl = TextEditingController();
    final waveformBars = controller.buildRecordedTimelineWaveformBars(
      totalTimelineMs: totalMs,
      barCount: 72,
    );

    final availableTabs = controller.revivalLabels
        .where((t) => !controller.isRevivalTabFull(t.id))
        .toList();
    String selectedTargetTabId =
        availableTabs.any((t) => t.id == controller.activeRevivalLabelId)
            ? controller.activeRevivalLabelId
            : (availableTabs.isNotEmpty ? availableTabs.first.id : '');

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: StatefulBuilder(
          builder: (sCtx, setLocal) {
            final safeTotal = max<double>(500.0, totalMs.toDouble());
            final startVal = clipStartMs.clamp(0.0, safeTotal - 200.0);
            final endVal = clipEndMs.clamp(
              min<double>(safeTotal, startVal + 200.0),
              min<double>(safeTotal, startVal + maxClipMs.toDouble()),
            );
            final spanSec = ((endVal - startVal) / 1000.0).toStringAsFixed(1);
            final noAvailableTab = availableTabs.isEmpty;

            return AlertDialog(
              backgroundColor: const Color(0xFF151522),
              title: Text(
                i18n.isEn ? 'Trim Clip (Max 15s)' : (i18n.isZhCn ? '音频裁剪（最长15秒）' : (i18n.isZhTw ? '音訊剪輯（最長15秒）' : '音声切り抜き（最大15秒）')),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${(startVal / 1000).toStringAsFixed(1)}s - ${(endVal / 1000).toStringAsFixed(1)}s (${spanSec}s)',
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 54,
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D0D16),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: CustomPaint(
                        painter: _TrimWaveformPainter(
                          bars: waveformBars,
                          startFraction: (startVal / safeTotal).clamp(0.0, 1.0),
                          endFraction: (endVal / safeTotal).clamp(0.0, 1.0),
                        ),
                      ),
                    ),
                    RangeSlider(
                      min: 0.0,
                      max: safeTotal,
                      values: RangeValues(startVal, endVal),
                      onChanged: (values) {
                        double nextStart = values.start.clamp(0.0, safeTotal - 200.0);
                        double nextEnd = values.end.clamp(nextStart + 200.0, safeTotal);
                        if (nextEnd - nextStart > maxClipMs) {
                          if ((nextStart - startVal).abs() > (nextEnd - endVal).abs()) {
                            nextEnd = min<double>(safeTotal, nextStart + maxClipMs);
                          } else {
                            nextStart = max<double>(0.0, nextEnd - maxClipMs);
                          }
                        }
                        setLocal(() {
                          clipStartMs = nextStart;
                          clipEndMs = nextEnd;
                        });
                      },
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await controller.previewRecordedTimeline(
                            startOffsetMs: startVal.round(),
                            endOffsetMs: endVal.round(),
                          );
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: Text(
                          i18n.isEn ? 'Preview Range' : (i18n.isZhCn ? '试听区间' : (i18n.isZhTw ? '試聽區間' : '区間を試聴')),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      i18n.isEn ? 'Destination Revival Tab' : (i18n.isZhCn ? '保存目标回忆分标签页' : (i18n.isZhTw ? '儲存目標回憶分頁' : '保存先リバイバルタブ')),
                      style: const TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                    const SizedBox(height: 4),
                    if (noAvailableTab)
                      Text(
                        i18n.isEn
                            ? 'All Revival tabs are full (12 clips each).'
                            : (i18n.isZhCn ? '所有回忆分标签页均已满（每个最多12条）。' : (i18n.isZhTw ? '所有回憶分頁均已滿（每個最多12則）。' : 'すべてのリバイバルタブが満タン（各12クリップ）です。')),
                        style: const TextStyle(fontSize: 12, color: Colors.redAccent),
                      )
                    else
                      DropdownButtonFormField<String>(
                        value: selectedTargetTabId,
                        dropdownColor: const Color(0xFF1D1D2E),
                        items: availableTabs.map((tab) {
                          final count = controller.clipsForRevivalTab(tab.id).length;
                          return DropdownMenuItem<String>(
                            value: tab.id,
                            child: Text(
                              '${MuseumController.formatTabDisplayName(tab.name)} ($count/${MuseumController.maxRevivalClipsPerTab})',
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setLocal(() => selectedTargetTabId = val);
                          }
                        },
                      ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameCtrl,
                      decoration: InputDecoration(
                        labelText: i18n.isEn ? 'Clip Name (Optional)' : (i18n.isZhCn ? '片段名称（可选）' : (i18n.isZhTw ? '片段名稱（選填）' : 'クリップ名（任意）')),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    await controller.stopRecordedTimelinePreview();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Text(i18n.cancel),
                ),
                FilledButton(
                  onPressed: noAvailableTab
                      ? null
                      : () async {
                          await controller.stopRecordedTimelinePreview();
                          final clip = await controller.createClipFromRecordedEvents(
                            customTitle: nameCtrl.text,
                            targetTabId: selectedTargetTabId,
                            clipStartOffsetMs: startVal.round(),
                            clipEndOffsetMs: endVal.round(),
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                          if (clip != null && mounted) {
                            _showBriefToast(
                              i18n.isEn ? 'Saved to Revival!' : (i18n.isZhCn ? '已保存到回忆模式！' : (i18n.isZhTw ? '已儲存到回憶模式！' : 'リバイバルに保存しました！')),
                              seconds: 2,
                            );
                          }
                        },
                  child: Text(i18n.save),
                ),
              ],
            );
          },
        ),
      ),
    );

    await controller.stopRecordedTimelinePreview();
  }

  Future<void> _onToggleRecordPressed() async {
    final i18n = _i18n;
    if (!controller.isRecordingBuffer) {
      if (!await _handleSelectionDeleteOnScreenSwitch()) {
        return;
      }
      await controller.toggleBufferRecording();
      _showBriefToast(
        i18n.isEn ? 'Recording started (rolling 60s).' : (i18n.isZhCn ? '开始录音（记录最近60秒）。' : (i18n.isZhTw ? '開始錄音（記錄最近60秒）。' : '録音を開始しました（直近60秒を記録）。')),
        seconds: 2,
      );
    } else {
      await controller.toggleBufferRecording();
      if (!mounted) return;
      await _showClipTrimmerDialog();
    }
  }

  Future<void> _onSelectionDeleteButtonPressed() async {
    final i18n = _i18n;
    if (!controller.isSelectionDeleteMode) {
      await controller.enterSelectionDeleteMode();
      _showBriefToast(
        i18n.isEn ? 'Select items to delete.' : (i18n.isZhCn ? '请选择要删除的项目。' : (i18n.isZhTw ? '請選擇要刪除的項目。' : '削除したい項目を選択してください。')),
        seconds: 2,
      );
      return;
    }

    final count = controller.selectedDeleteCount;
    if (count == 0) {
      controller.cancelSelectionDeleteMode();
      _showBriefToast(
        i18n.isEn ? 'Select delete cancelled.' : (i18n.isZhCn ? '已取消选择删除。' : (i18n.isZhTw ? '已取消選擇刪除。' : '選択削除をキャンセルしました。')),
        seconds: 2,
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: const Color(0xFF151522),
          title: Text(
            i18n.isEn ? 'Confirm Delete' : (i18n.isZhCn ? '选择删除确认' : (i18n.isZhTw ? '選擇刪除確認' : '選択削除の確認')),
          ),
          content: Text(
            i18n.isEn
                ? 'Delete $count selected item(s)?'
                : (i18n.isZhCn ? '要删除已选的 $count 项吗？' : (i18n.isZhTw ? '要刪除已選的 $count 項嗎？' : '選択した $count 件を削除しますか？')),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(i18n.no),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(i18n.yes),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      final deleted = await controller.executeSelectionDelete();
      _showBriefToast(
        i18n.isEn ? 'Deleted $deleted item(s).' : (i18n.isZhCn ? '已删除 $deleted 项。' : (i18n.isZhTw ? '已刪除 $deleted 項。' : '$deleted件削除しました。')),
        seconds: 2,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final i18n = _i18n;
    final label = controller.currentLabel;
    final isDj = controller.currentMode == PlayMode.dj;
    final isRevival = controller.currentMode == PlayMode.revival;
    final isConcert = controller.currentMode == PlayMode.concert;
    final activeIds = controller.activeButtonIds;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A10),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              controller.activeBackgroundAssetPath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          Positioned.fill(
            child: Container(
              color: const Color(0xFF0A0A10).withOpacity(0.55),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                if (!controller.isFullScreen) _buildTopHeader(i18n),
                _buildModeBar(i18n),
                if (controller.currentMode == PlayMode.autoTimer)
                  _buildAutoTimerBar(i18n),
                if (!controller.isFullScreen) _buildTabBar(i18n),
                Expanded(
                  child: isConcert
                      ? _buildConcertComingSoon()
                      : (isRevival
                          ? _buildRevivalGrid(label, activeIds, i18n)
                          : _buildButtonGrid(label, activeIds, isDj, i18n)),
                ),
                if (!controller.isFullScreen) _buildBottomActionBar(label, i18n),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopHeader(AppI18n i18n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      color: const Color(0xFF12121D).withOpacity(0.9),
      child: Row(
        children: [
          const Icon(Icons.graphic_eq, color: Color(0xFFFF2A85), size: 20),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              i18n.appTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
          TextButton.icon(
            onPressed: _showCostumeShopDialog,
            icon: const Icon(Icons.storefront, size: 16, color: Color(0xFFFF2A85)),
            label: const Text(
              'SHOP',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            tooltip: i18n.guideDialogTitle,
            onPressed: _showAppGuideDialog,
            icon: const Icon(Icons.help_outline, size: 20, color: Color(0xFF00F0FF)),
          ),
          IconButton(
            tooltip: i18n.isEn ? 'Full Screen' : (i18n.isZhCn ? '全屏切换' : (i18n.isZhTw ? '全螢幕切換' : '全画面切替')),
            onPressed: () {
              controller.toggleFullScreen();
              _applySystemUi(controller.isFullScreen);
            },
            icon: Icon(
              controller.isFullScreen ? Icons.fullscreen_exit : Icons.fullscreen,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeBar(AppI18n i18n) {
    return Container(
      height: 56,
      color: const Color(0xFF151522).withOpacity(0.92),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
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
              await controller.setPlayMode(mode);
            },
            onLongPress: () => _showModeDescriptionDialog(mode),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFFFF2A85).withOpacity(0.25)
                    : const Color(0xFF1E1E2E),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selected ? const Color(0xFFFF2A85) : Colors.white12,
                  width: selected ? 1.5 : 1.0,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    _modeAssetPath(mode),
                    width: 20,
                    height: 20,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.play_circle_outline,
                      size: 18,
                      color: Color(0xFF00F0FF),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _modeLabel(mode),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: selected ? Colors.white : Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAutoTimerBar(AppI18n i18n) {
    final pattern = controller.autoTimerPattern;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: const Color(0xFF181828).withOpacity(0.95),
      child: Row(
        children: [
          Text(
            '${controller.autoIntervalSec}s',
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00F0FF),
            ),
          ),
          Expanded(
            child: Slider(
              min: 3,
              max: 120,
              value: controller.autoIntervalSec.toDouble(),
              onChanged: (v) => controller.setAutoIntervalSec(v.round()),
            ),
          ),
          GestureDetector(
            onTap: () async {
              await controller.cycleAutoTimerPattern();
            },
            onLongPress: () => _showAutoTimerPatternDescriptionDialog(pattern),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF24243B),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF00F0FF)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _autoTimerPatternIcon(pattern),
                    size: 16,
                    color: const Color(0xFF00F0FF),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _autoTimerPatternLabel(pattern),
                    style: const TextStyle(
                      fontSize: 11.5,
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

  Widget _buildTabBar(AppI18n i18n) {
    final tabs = controller.visibleTabs;
    final currentId = controller.currentLabel.id;

    return Container(
      height: 44,
      color: const Color(0xFF12121D).withOpacity(0.9),
      child: Row(
        children: [
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              itemCount: tabs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (_, idx) {
                final tab = tabs[idx];
                final isSelected = tab.id == currentId;
                return GestureDetector(
                  onTap: () async {
                    if (!await _handleSelectionDeleteOnScreenSwitch()) {
                      return;
                    }
                    await controller.selectLabel(tab.id);
                  },
                  onDoubleTap: () => _showRenameTabDialog(tab),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF00F0FF).withOpacity(0.2)
                          : const Color(0xFF1C1C2C),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF00F0FF)
                            : Colors.white12,
                      ),
                    ),
                    child: Text(
                      MuseumController.formatTabDisplayName(tab.name),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : Colors.white70,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          IconButton(
            onPressed: _showAddTabDialog,
            icon: const Icon(Icons.add_circle_outline, color: Color(0xFF00F0FF)),
          ),
        ],
      ),
    );
  }

  Widget _buildConcertComingSoon() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.music_note, size: 48, color: Color(0xFFFF2A85)),
          SizedBox(height: 10),
          Text(
            '𝙲𝚘𝚖𝚒𝚗𝚐 𝚜𝚘𝚘𝚗...',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtonGrid(
    LabelModel label,
    List<String> activeIds,
    bool isDj,
    AppI18n i18n,
  ) {
    final cols = label.gridColumns.clamp(2, 4);
    final buttons = label.buttons;
    if (buttons.isEmpty) {
      return Center(
        child: Text(
          i18n.isEn
              ? 'Tap "Place" below to add sound buttons.'
              : (i18n.isZhCn ? '点击下方“配置”添加音效按钮。' : (i18n.isZhTw ? '點擊下方「配置」新增音效按鈕。' : '下の「配置」からボタンを登録してください。')),
          style: const TextStyle(color: Colors.white60, fontSize: 13.5),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.95,
      ),
      itemCount: buttons.length,
      itemBuilder: (context, index) {
        final btn = buttons[index];
        final isActive = activeIds.contains(btn.id);
        final isSelectedDel = controller.isItemSelectedForDelete(btn.id);

        return Column(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  if (controller.isSelectionDeleteMode) {
                    controller.toggleSelectionForDelete(btn.id);
                  } else {
                    controller.onButtonTapped(btn);
                  }
                },
                onLongPressStart: isDj
                    ? (_) => controller.pressDjKey(btn)
                    : null,
                onLongPressEnd: isDj
                    ? (_) => controller.releaseDjKey(btn.id)
                    : null,
                child: Container(
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(0xFFFF2A85).withOpacity(0.32)
                        : const Color(0xFF191928).withOpacity(0.9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelectedDel
                          ? Colors.redAccent
                          : (isActive
                              ? const Color(0xFFFF2A85)
                              : const Color(0xFF00F0FF).withOpacity(0.45)),
                      width: (isActive || isSelectedDel) ? 2.0 : 1.2,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: btn.normalAssetPath != null
                            ? Image.asset(
                                isActive && btn.activeAssetPath != null
                                    ? btn.activeAssetPath!
                                    : btn.normalAssetPath!,
                                fit: BoxFit.contain,
                                gaplessPlayback: true,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.volume_up,
                                  size: 32,
                                  color: Color(0xFF00F0FF),
                                ),
                              )
                            : Icon(
                                isActive ? Icons.graphic_eq : Icons.volume_up,
                                size: 32,
                                color: isActive
                                    ? const Color(0xFFFF2A85)
                                    : const Color(0xFF00F0FF),
                              ),
                      ),
                      if (controller.isSelectionDeleteMode)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: Icon(
                            isSelectedDel
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: isSelectedDel ? Colors.redAccent : Colors.white70,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            GestureDetector(
              onDoubleTap: () => _showEditButtonDialog(btn),
              child: Text(
                btn.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRevivalGrid(
    LabelModel label,
    List<String> activeIds,
    AppI18n i18n,
  ) {
    final clips = controller.clipsForRevivalTab(label.id);
    final cols = label.gridColumns.clamp(2, 4);
    if (clips.isEmpty) {
      return Center(
        child: Text(
          i18n.isEn
              ? 'No saved clips in this Revival tab.'
              : (i18n.isZhCn ? '此回忆分标签页中还没有保存的片段。' : (i18n.isZhTw ? '此回憶分頁中還沒有儲存的片段。' : 'このリバイバルタブに保存されたクリップはありません。')),
          style: const TextStyle(color: Colors.white60, fontSize: 13.5),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.0,
      ),
      itemCount: clips.length,
      itemBuilder: (context, index) {
        final clip = clips[index];
        final isPlaying = controller.playingRevivalClipId == clip.id;
        final isSelectedDel = controller.isItemSelectedForDelete(clip.id);

        return GestureDetector(
          onTap: () {
            if (controller.isSelectionDeleteMode) {
              controller.toggleSelectionForDelete(clip.id);
            } else {
              controller.playRevivalClip(clip);
            }
          },
          onDoubleTap: () => _showEditRevivalClipDialog(clip),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isPlaying
                  ? const Color(0xFFFF2A85).withOpacity(0.3)
                  : const Color(0xFF191928).withOpacity(0.92),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelectedDel
                    ? Colors.redAccent
                    : (isPlaying
                        ? const Color(0xFFFF2A85)
                        : const Color(0xFF00F0FF).withOpacity(0.5)),
                width: (isPlaying || isSelectedDel) ? 2.0 : 1.2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isPlaying ? Icons.stop_circle : Icons.album,
                  size: 30,
                  color: isPlaying ? const Color(0xFFFF2A85) : const Color(0xFF00F0FF),
                ),
                const SizedBox(height: 6),
                Text(
                  clip.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomActionBar(LabelModel label, AppI18n i18n) {
    final isRevival = controller.currentMode == PlayMode.revival;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      color: const Color(0xFF12121D).withOpacity(0.94),
      child: Row(
        children: [
          if (!isRevival)
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFF2A85),
                  foregroundColor: Colors.white,
                ),
                onPressed: _onPlaceButtonPressed,
                icon: const Icon(Icons.add, size: 18),
                label: Text(
                  i18n.isEn ? 'Place' : (i18n.isZhCn ? '配置' : (i18n.isZhTw ? '配置' : '配置')),
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          if (!isRevival) const SizedBox(width: 6),
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                final nextCols = label.gridColumns >= 4 ? 2 : label.gridColumns + 1;
                controller.setGridColumns(nextCols);
              },
              child: Text(
                i18n.isEn
                    ? '${label.gridColumns} Cols'
                    : (i18n.isZhCn ? '${label.gridColumns}列' : (i18n.isZhTw ? '${label.gridColumns}列' : '${label.gridColumns}列')),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: controller.isRecordingBuffer
                    ? Colors.redAccent
                    : const Color(0xFF232338),
                foregroundColor: Colors.white,
              ),
              onPressed: _onToggleRecordPressed,
              icon: Icon(
                controller.isRecordingBuffer ? Icons.stop : Icons.fiber_manual_record,
                size: 16,
              ),
              label: Text(
                controller.isRecordingBuffer
                    ? '${controller.recordedBufferSec}s'
                    : (i18n.isEn ? 'Rec' : (i18n.isZhCn ? '录音' : (i18n.isZhTw ? '錄音' : '録音'))),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor:
                    controller.isSelectionDeleteMode ? Colors.redAccent : Colors.white70,
                side: BorderSide(
                  color: controller.isSelectionDeleteMode
                      ? Colors.redAccent
                      : Colors.white24,
                ),
              ),
              onPressed: _onSelectionDeleteButtonPressed,
              child: Text(
                controller.isSelectionDeleteMode
                    ? '${controller.selectedDeleteCount}'
                    : (i18n.isEn ? 'Del' : (i18n.isZhCn ? '选择删除' : (i18n.isZhTw ? '選擇刪除' : '選択削除'))),
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrimWaveformPainter extends CustomPainter {
  final List<double> bars;
  final double startFraction;
  final double endFraction;

  const _TrimWaveformPainter({
    required this.bars,
    required this.startFraction,
    required this.endFraction,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty || size.width <= 0 || size.height <= 0) return;
    final sFrac = startFraction.clamp(0.0, 1.0);
    final eFrac = endFraction.clamp(sFrac, 1.0);

    final selPaint = Paint()
      ..color = const Color(0xFF00F0FF).withOpacity(0.18)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTRB(sFrac * size.width, 0, eFrac * size.width, size.height),
      selPaint,
    );

    final activeBarPaint = Paint()
      ..color = const Color(0xFF00F0FF)
      ..strokeWidth = max<double>(1.5, size.width / (bars.length * 1.6))
      ..strokeCap = StrokeCap.round;

    final dimBarPaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = max<double>(1.5, size.width / (bars.length * 1.6))
      ..strokeCap = StrokeCap.round;

    final midY = size.height / 2;
    for (int i = 0; i < bars.length; i++) {
      final frac = bars.length == 1 ? 0.0 : i / (bars.length - 1);
      final x = frac * size.width;
      final amp = bars[i].clamp(0.03, 1.0);
      final halfH = max<double>(2.0, amp * (size.height * 0.44));
      final inRange = frac >= sFrac && frac <= eFrac;
      canvas.drawLine(
        Offset(x, midY - halfH),
        Offset(x, midY + halfH),
        inRange ? activeBarPaint : dimBarPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TrimWaveformPainter oldDelegate) {
    return oldDelegate.bars != bars ||
        oldDelegate.startFraction != startFraction ||
        oldDelegate.endFraction != endFraction;
  }
}
