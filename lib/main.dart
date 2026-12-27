import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:video_player/video_player.dart';
import 'background_audio_service.dart';
import 'museum_controller.dart';
import 'voice_effects.dart';
import 'kp_wallet.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

String localizeUiText(AppLanguage language, String japanese) {
  const translations = <String, Map<AppLanguage, String>>{
    '音声加工': {AppLanguage.en: 'Voice Effects', AppLanguage.zhHans: '声音处理', AppLanguage.zhHant: '聲音處理'},
    '基本': {AppLanguage.en: 'Basic', AppLanguage.zhHans: '基本', AppLanguage.zhHant: '基本'},
    '特殊': {AppLanguage.en: 'Special', AppLanguage.zhHans: '特殊', AppLanguage.zhHant: '特殊'},
    '特殊2': {AppLanguage.en: 'Special 2', AppLanguage.zhHans: '特殊2', AppLanguage.zhHant: '特殊2'},
    '簡易': {AppLanguage.en: 'Quick', AppLanguage.zhHans: '简易', AppLanguage.zhHant: '簡易'},
    '簡易2': {AppLanguage.en: 'Quick 2', AppLanguage.zhHans: '简易2', AppLanguage.zhHant: '簡易2'},
    '簡易2に保存': {AppLanguage.en: 'Save to Quick 2', AppLanguage.zhHans: '保存到简易2', AppLanguage.zhHant: '儲存至簡易2'},
    '簡易2を呼び出す': {AppLanguage.en: 'Load Quick 2', AppLanguage.zhHans: '载入简易2', AppLanguage.zhHant: '載入簡易2'},
    '現在の設定を簡易2に保存': {AppLanguage.en: 'Save Current Settings to Quick 2', AppLanguage.zhHans: '将当前设置保存到简易2', AppLanguage.zhHant: '將目前設定儲存至簡易2'},
    '未保存': {AppLanguage.en: 'Not Saved', AppLanguage.zhHans: '未保存', AppLanguage.zhHant: '未儲存'},
    '録音中': {AppLanguage.en: 'Recording', AppLanguage.zhHans: '录音中', AppLanguage.zhHant: '錄音中'},
    '最短期限': {AppLanguage.en: 'Earliest Expiry', AppLanguage.zhHans: '最早到期', AppLanguage.zhHant: '最早到期'},
    'プリセット': {AppLanguage.en: 'Presets', AppLanguage.zhHans: '预设', AppLanguage.zhHant: '預設'},
    'プリセット2': {AppLanguage.en: 'Preset 2', AppLanguage.zhHans: '预设2', AppLanguage.zhHant: '預設2'},
    '声の高さ': {AppLanguage.en: 'Pitch', AppLanguage.zhHans: '音高', AppLanguage.zhHant: '音高'},
    '声の明るさ・硬さ': {AppLanguage.en: 'Brightness / Texture', AppLanguage.zhHans: '明亮度 / 音色硬度', AppLanguage.zhHant: '明亮度 / 音色硬度'},
    '声道・響きの輪郭': {AppLanguage.en: 'Vocal Tract / Resonance', AppLanguage.zhHans: '声道 / 共鸣轮廓', AppLanguage.zhHant: '聲道 / 共鳴輪廓'},
    '低音の厚み': {AppLanguage.en: 'Bass', AppLanguage.zhHans: '低音厚度', AppLanguage.zhHant: '低音厚度'},
    'エコー': {AppLanguage.en: 'Echo', AppLanguage.zhHans: '回声', AppLanguage.zhHant: '回聲'},
    'ロボット変調の深さ': {AppLanguage.en: 'Robot Modulation Depth', AppLanguage.zhHans: '机器人调制深度', AppLanguage.zhHant: '機器人調變深度'},
    'ロボット原音ミックス': {AppLanguage.en: 'Robot / Original Mix', AppLanguage.zhHans: '机器人 / 原声混合', AppLanguage.zhHant: '機器人 / 原聲混合'},
    '歪み': {AppLanguage.en: 'Distortion', AppLanguage.zhHans: '失真', AppLanguage.zhHant: '失真'},
    'トレモロ': {AppLanguage.en: 'Tremolo', AppLanguage.zhHans: '颤音', AppLanguage.zhHant: '顫音'},
    'ラジオ帯域': {AppLanguage.en: 'Radio Band', AppLanguage.zhHans: '收音机频段', AppLanguage.zhHant: '收音機頻段'},
    'コーラス': {AppLanguage.en: 'Chorus', AppLanguage.zhHans: '合唱', AppLanguage.zhHant: '合唱'},
    'リバーブ': {AppLanguage.en: 'Reverb', AppLanguage.zhHans: '混响', AppLanguage.zhHant: '混響'},
    '電話・メガホン': {AppLanguage.en: 'Telephone / Megaphone', AppLanguage.zhHans: '电话 / 扩音器', AppLanguage.zhHant: '電話 / 擴音器'},
    'ビットクラッシュ': {AppLanguage.en: 'Bitcrush', AppLanguage.zhHans: '位元粉碎', AppLanguage.zhHant: '位元粉碎'},
    '低い / 暗い': {AppLanguage.en: 'Low / Dark', AppLanguage.zhHans: '低 / 暗', AppLanguage.zhHant: '低 / 暗'},
    '高い / 明るい': {AppLanguage.en: 'High / Bright', AppLanguage.zhHans: '高 / 明亮', AppLanguage.zhHant: '高 / 明亮'},
    '原音を視聴': {AppLanguage.en: 'Preview Original', AppLanguage.zhHans: '试听原声', AppLanguage.zhHant: '試聽原聲'},
    '加工音を視聴': {AppLanguage.en: 'Preview Processed', AppLanguage.zhHans: '试听处理音', AppLanguage.zhHant: '試聽處理音'},
    '加工中…': {AppLanguage.en: 'Processing…', AppLanguage.zhHans: '处理中…', AppLanguage.zhHant: '處理中…'},
    'この加工音を使う': {AppLanguage.en: 'Use This Processed Audio', AppLanguage.zhHans: '使用此处理音频', AppLanguage.zhHant: '使用此處理音訊'},
    'プリセット保存': {AppLanguage.en: 'Save Preset', AppLanguage.zhHans: '保存预设', AppLanguage.zhHant: '儲存預設'},
    'プリセット名': {AppLanguage.en: 'Preset Name', AppLanguage.zhHans: '预设名称', AppLanguage.zhHant: '預設名稱'},
    'プリセット2を呼び出す': {AppLanguage.en: 'Load Preset 2', AppLanguage.zhHans: '载入预设2', AppLanguage.zhHant: '載入預設2'},
    'プリセット2に保存': {AppLanguage.en: 'Save to Preset 2', AppLanguage.zhHans: '保存到预设2', AppLanguage.zhHant: '儲存至預設2'},
    '現在の設定をプリセット2に保存': {AppLanguage.en: 'Save Current Settings to Preset 2', AppLanguage.zhHans: '将当前设置保存到预设2', AppLanguage.zhHant: '將目前設定儲存至預設2'},
    '上書き確認': {AppLanguage.en: 'Confirm Overwrite', AppLanguage.zhHans: '确认覆盖', AppLanguage.zhHant: '確認覆寫'},
    '上書き': {AppLanguage.en: 'Overwrite', AppLanguage.zhHans: '覆盖', AppLanguage.zhHant: '覆寫'},
    '保存': {AppLanguage.en: 'Save', AppLanguage.zhHans: '保存', AppLanguage.zhHant: '儲存'},
    'キャンセル': {AppLanguage.en: 'Cancel', AppLanguage.zhHans: '取消', AppLanguage.zhHant: '取消'},
    '戻る': {AppLanguage.en: 'Back', AppLanguage.zhHans: '返回', AppLanguage.zhHant: '返回'},
    '閉じる': {AppLanguage.en: 'Close', AppLanguage.zhHans: '关闭', AppLanguage.zhHant: '關閉'},
    'マイボイスを録音': {AppLanguage.en: 'Record My Voice', AppLanguage.zhHans: '录制我的声音', AppLanguage.zhHant: '錄製我的聲音'},
    '範囲内再生（開始位置〜終了位置）': {AppLanguage.en: 'Play Selected Range', AppLanguage.zhHans: '播放选定范围', AppLanguage.zhHant: '播放選定範圍'},
    '再生区間': {AppLanguage.en: 'Playback Range', AppLanguage.zhHans: '播放区间', AppLanguage.zhHant: '播放區間'},
    'ボタン名': {AppLanguage.en: 'Button Name', AppLanguage.zhHans: '按钮名称', AppLanguage.zhHant: '按鈕名稱'},
    '録音開始': {AppLanguage.en: 'Start Recording', AppLanguage.zhHans: '开始录音', AppLanguage.zhHant: '開始錄音'},
    '録音を停止': {AppLanguage.en: 'Stop Recording', AppLanguage.zhHans: '停止录音', AppLanguage.zhHant: '停止錄音'},
    '録り直す': {AppLanguage.en: 'Record Again', AppLanguage.zhHans: '重新录制', AppLanguage.zhHant: '重新錄製'},
    '録音データの削除確認': {AppLanguage.en: 'Confirm Recording Deletion', AppLanguage.zhHans: '确认删除录音', AppLanguage.zhHant: '確認刪除錄音'},
    '削除して続行': {AppLanguage.en: 'Delete and Continue', AppLanguage.zhHans: '删除并继续', AppLanguage.zhHant: '刪除並繼續'},
    'タブ追加（+）': {AppLanguage.en: 'Add Tab (+)', AppLanguage.zhHans: '添加标签页（+）', AppLanguage.zhHant: '新增分頁（+）'},
    'コンサート': {AppLanguage.en: 'Concert', AppLanguage.zhHans: '演唱会', AppLanguage.zhHant: '演唱會'},
    'チケット売り場＆コンサート選択': {AppLanguage.en: 'Ticket Booth & Concert Selection', AppLanguage.zhHans: '售票处与演唱会选择', AppLanguage.zhHant: '售票處與演唱會選擇'},
    '所持チケット: ': {AppLanguage.en: 'Tickets: ', AppLanguage.zhHans: '持有门票：', AppLanguage.zhHant: '持有門票：'},
    '開催中コンサート一覧': {AppLanguage.en: 'Current Concerts', AppLanguage.zhHans: '正在举办的演唱会', AppLanguage.zhHant: '目前舉辦中的演唱會'},
    '現在保存先にZIPがありません。': {AppLanguage.en: 'There are no ZIP files in the current storage location.', AppLanguage.zhHans: '当前保存位置没有ZIP文件。', AppLanguage.zhHant: '目前儲存位置沒有ZIP檔案。'},
    'ダウンロード開始': {AppLanguage.en: 'Start Download', AppLanguage.zhHans: '开始下载', AppLanguage.zhHant: '開始下載'},
    'ダウンロード中断': {AppLanguage.en: 'Pause Download', AppLanguage.zhHans: '中断下载', AppLanguage.zhHant: '中斷下載'},
    '再試行': {AppLanguage.en: 'Retry', AppLanguage.zhHans: '重试', AppLanguage.zhHant: '重試'},
    '新規保存': {AppLanguage.en: 'Save New', AppLanguage.zhHans: '新建保存', AppLanguage.zhHant: '新增儲存'},
    '呼び出す': {AppLanguage.en: 'Load', AppLanguage.zhHans: '载入', AppLanguage.zhHant: '載入'},
    '削除確認': {AppLanguage.en: 'Confirm Deletion', AppLanguage.zhHans: '确认删除', AppLanguage.zhHant: '確認刪除'},
    '保存したプリセットはありません。': {AppLanguage.en: 'No saved presets.', AppLanguage.zhHans: '没有已保存的预设。', AppLanguage.zhHant: '沒有已儲存的預設。'},
    '簡易2に保存できるプリセットは最大12個です。': {AppLanguage.en: 'You can save up to 12 presets in Quick 2.', AppLanguage.zhHans: '简易2最多可保存12个预设。', AppLanguage.zhHant: '簡易2最多可儲存12個預設。'},
    'ダウンロード中断・保存済みデータから再開できます': {AppLanguage.en: 'Download interrupted. You can resume from saved data.', AppLanguage.zhHans: '下载已中断。可以从已保存的数据继续。', AppLanguage.zhHant: '下載已中斷。可以從已儲存的資料繼續。'},
    '映像': {AppLanguage.en: 'Video', AppLanguage.zhHans: '影像', AppLanguage.zhHant: '影像'},
    'このコンサートに音声ボタンがありません。': {AppLanguage.en: 'This concert has no audio buttons.', AppLanguage.zhHans: '此演唱会没有音频按钮。', AppLanguage.zhHant: '此演唱會沒有音訊按鈕。'},
    'OK': {AppLanguage.en: 'OK', AppLanguage.zhHans: '确定', AppLanguage.zhHant: '確定'},
    '選択削除の確認': {AppLanguage.en: 'Confirm Selected Deletion', AppLanguage.zhHans: '确认删除所选项目', AppLanguage.zhHant: '確認刪除所選項目'},
    '選択削除を中止しますか？': {AppLanguage.en: 'Cancel selection deletion?', AppLanguage.zhHans: '要取消选择删除吗？', AppLanguage.zhHant: '要取消選取刪除嗎？'},
    'いいえ': {AppLanguage.en: 'No', AppLanguage.zhHans: '否', AppLanguage.zhHant: '否'},
    'はい': {AppLanguage.en: 'Yes', AppLanguage.zhHans: '是', AppLanguage.zhHant: '是'},
    '詳細ガイド': {AppLanguage.en: 'Detailed Guide', AppLanguage.zhHans: '详细指南', AppLanguage.zhHant: '詳細指南'},
    'タイトルへ': {AppLanguage.en: 'Back to Title', AppLanguage.zhHans: '返回标题', AppLanguage.zhHant: '返回標題'},
    'タブ名を変更': {AppLanguage.en: 'Rename Tab', AppLanguage.zhHans: '重命名标签页', AppLanguage.zhHant: '重新命名分頁'},
    '変更': {AppLanguage.en: 'Change', AppLanguage.zhHans: '更改', AppLanguage.zhHant: '變更'},
    '手元のボタン枠が足りません': {AppLanguage.en: 'Not Enough Button Slots', AppLanguage.zhHans: '按钮栏位不足', AppLanguage.zhHant: '按鈕欄位不足'},
    '30秒広告（+2個）': {AppLanguage.en: '30-second Ad (+2)', AppLanguage.zhHans: '观看30秒广告（+2个）', AppLanguage.zhHant: '觀看30秒廣告（+2個）'},
    '購入（満20個）': {AppLanguage.en: 'Purchase (20 Slots)', AppLanguage.zhHans: '购买（扩展至20个）', AppLanguage.zhHant: '購買（擴充至20個）'},
    '広告再生中（モック）': {AppLanguage.en: 'Ad Playing (Demo)', AppLanguage.zhHans: '广告播放中（模拟）', AppLanguage.zhHant: '廣告播放中（模擬）'},
    '広告で追加（4個所持）': {AppLanguage.en: 'Add via Ad (4 Slots)', AppLanguage.zhHans: '观看广告添加（拥有4个）', AppLanguage.zhHant: '觀看廣告新增（持有4個）'},
    '購入で追加（満20個）': {AppLanguage.en: 'Add by Purchase (20 Slots)', AppLanguage.zhHans: '购买添加（扩展至20个）', AppLanguage.zhHant: '購買新增（擴充至20個）'},
    '着せ替えボタンの選択': {AppLanguage.en: 'Choose Costume Button', AppLanguage.zhHans: '选择换装按钮', AppLanguage.zhHant: '選擇換裝按鈕'},
    '(※)ダブルタップで選択出来ます。': {AppLanguage.en: '(※) Double-tap to select.', AppLanguage.zhHans: '（※）双击即可选择。', AppLanguage.zhHant: '（※）點兩下即可選擇。'},
    '購入済のみ表示': {AppLanguage.en: 'Show Purchased Only', AppLanguage.zhHans: '仅显示已购买', AppLanguage.zhHant: '僅顯示已購買'},
    '購入済みのボタンがありません': {AppLanguage.en: 'No purchased buttons.', AppLanguage.zhHans: '没有已购买的按钮。', AppLanguage.zhHant: '沒有已購買的按鈕。'},
    '指定時間再生': {AppLanguage.en: 'Timed Playback', AppLanguage.zhHans: '定时播放', AppLanguage.zhHant: '定時播放'},
    'ボタンの削除': {AppLanguage.en: 'Delete Button', AppLanguage.zhHans: '删除按钮', AppLanguage.zhHant: '刪除按鈕'},
    '削除する': {AppLanguage.en: 'Delete', AppLanguage.zhHans: '删除', AppLanguage.zhHant: '刪除'},
    'このボタンを削除': {AppLanguage.en: 'Delete This Button', AppLanguage.zhHans: '删除此按钮', AppLanguage.zhHant: '刪除此按鈕'},
    'ボタン登録方法を選択': {AppLanguage.en: 'Choose Button Registration Method', AppLanguage.zhHans: '选择按钮注册方式', AppLanguage.zhHant: '選擇按鈕登錄方式'},
    '端末から選ぶ': {AppLanguage.en: 'Choose from Device', AppLanguage.zhHans: '从设备选择', AppLanguage.zhHant: '從裝置選擇'},
    '着せ替えから選ぶ': {AppLanguage.en: 'Choose Costume', AppLanguage.zhHans: '从换装中选择', AppLanguage.zhHant: '從換裝中選擇'},
    '再生音声': {AppLanguage.en: 'Playback Audio', AppLanguage.zhHans: '播放音频', AppLanguage.zhHant: '播放音訊'},
    '列数を選択': {AppLanguage.en: 'Choose Column Count', AppLanguage.zhHans: '选择列数', AppLanguage.zhHant: '選擇欄數'},
    'ドパガキミュージアム': {AppLanguage.en: 'Dopagaki Museum', AppLanguage.zhHans: 'Dopagaki博物馆', AppLanguage.zhHant: 'Dopagaki博物館'},
    'SHOP': {AppLanguage.en: 'SHOP', AppLanguage.zhHans: '商店', AppLanguage.zhHant: '商店'},
    '全画面解除': {AppLanguage.en: 'Exit Full Screen', AppLanguage.zhHans: '退出全屏', AppLanguage.zhHant: '退出全螢幕'},
    '全画面': {AppLanguage.en: 'Full Screen', AppLanguage.zhHans: '全屏', AppLanguage.zhHant: '全螢幕'},
    '開催中のコンサート': {AppLanguage.en: 'Current Concerts', AppLanguage.zhHans: '正在举办的演唱会', AppLanguage.zhHant: '目前舉辦中的演唱會'},
    '開催中のコンサートはありません。': {AppLanguage.en: 'There are no current concerts.', AppLanguage.zhHans: '目前没有正在举办的演唱会。', AppLanguage.zhHant: '目前沒有正在舉辦的演唱會。'},
    'コンサートデータのダウンロード確認': {AppLanguage.en: 'Confirm Concert Data Download', AppLanguage.zhHans: '确认下载演唱会数据', AppLanguage.zhHant: '確認下載演唱會資料'},
    '中断': {AppLanguage.en: 'Pause', AppLanguage.zhHans: '中断', AppLanguage.zhHant: '中斷'},
    'DLして展開': {AppLanguage.en: 'Download & Extract', AppLanguage.zhHans: '下载并解压', AppLanguage.zhHant: '下載並解壓'},
    '子供': {AppLanguage.en: 'Child', AppLanguage.zhHans: '儿童', AppLanguage.zhHant: '兒童'},
    '幽霊': {AppLanguage.en: 'Ghost', AppLanguage.zhHans: '幽灵', AppLanguage.zhHant: '幽靈'},
    'ロボット': {AppLanguage.en: 'Robot', AppLanguage.zhHans: '机器人', AppLanguage.zhHant: '機器人'},
    'ラジオ': {AppLanguage.en: 'Radio', AppLanguage.zhHans: '收音机', AppLanguage.zhHant: '收音機'},
    '女性': {AppLanguage.en: 'Female', AppLanguage.zhHans: '女性', AppLanguage.zhHant: '女性'},
    '男性': {AppLanguage.en: 'Male', AppLanguage.zhHans: '男性', AppLanguage.zhHant: '男性'},
    '老人': {AppLanguage.en: 'Elderly', AppLanguage.zhHans: '老人', AppLanguage.zhHant: '老人'},
    'アニメ': {AppLanguage.en: 'Anime', AppLanguage.zhHans: '动漫', AppLanguage.zhHant: '動漫'},
    'モンスター': {AppLanguage.en: 'Monster', AppLanguage.zhHans: '怪物', AppLanguage.zhHant: '怪物'},
    '設定変更あり：適用時に再加工します。': {AppLanguage.en: 'Settings changed. Audio will be processed again when applied.', AppLanguage.zhHans: '设置已更改，应用时将重新处理音频。', AppLanguage.zhHant: '設定已變更，套用時將重新處理音訊。'},
    '現在の加工音を試聴できます。': {AppLanguage.en: 'You can preview the current processed audio.', AppLanguage.zhHans: '可以试听当前处理后的音频。', AppLanguage.zhHant: '可以試聽目前處理後的音訊。'},
    '加工音を保存できます。元音声も別に保持されます。': {AppLanguage.en: 'The processed audio can be saved. The original recording is kept separately.', AppLanguage.zhHans: '可以保存处理后的音频，原始录音也会单独保留。', AppLanguage.zhHant: '可以儲存處理後的音訊，原始錄音也會另外保留。'},
    '基本的な遊び方': {AppLanguage.en: 'Basic How to Play', AppLanguage.zhHans: '基本玩法', AppLanguage.zhHant: '基本玩法'},
    '音声加工を開く': {AppLanguage.en: 'Open Voice Effects', AppLanguage.zhHans: '打开声音处理', AppLanguage.zhHant: '開啟聲音處理'},
    '音声加工を再調整': {AppLanguage.en: 'Adjust Voice Effects', AppLanguage.zhHans: '重新调整声音处理', AppLanguage.zhHant: '重新調整聲音處理'},
    '加工後': {AppLanguage.en: 'Processed', AppLanguage.zhHans: '处理后', AppLanguage.zhHant: '處理後'},
    '元の声': {AppLanguage.en: 'Original Voice', AppLanguage.zhHans: '原声', AppLanguage.zhHant: '原聲'},
    '元音声で再生': {AppLanguage.en: 'Play Original Audio', AppLanguage.zhHans: '播放原始音频', AppLanguage.zhHant: '播放原始音訊'},
    '加工音で再生': {AppLanguage.en: 'Play Processed Audio', AppLanguage.zhHans: '播放处理后的音频', AppLanguage.zhHant: '播放處理後的音訊'},
    '着せ替え SHOP（猫ボタンタップで試聴）': {AppLanguage.en: 'Costume SHOP (tap cat buttons to preview)', AppLanguage.zhHans: '换装商店（点击猫咪按钮试听）', AppLanguage.zhHant: '換裝商店（點擊貓咪按鈕試聽）'},
    'コンサートは期間限定の為、開催の終了次第、今回のデータは消去されます。コンサート毎に追加パッチをダウンロードする必要があります。(※)購入した着せ替えは残ります。': {AppLanguage.en: 'Concerts are available for a limited time. When an event ends, its data is deleted. Each concert requires an additional patch download. Purchased costumes are retained.', AppLanguage.zhHans: '演唱会为限时活动，活动结束后本次数据将被删除。每场演唱会都需要下载额外补丁。（※）已购买的换装会保留。', AppLanguage.zhHant: '演唱會為限時活動，活動結束後本次資料將被刪除。每場演唱會都需要下載額外補丁。（※）已購買的換裝會保留。'},
  };
  var result = translations[japanese]?[language] ?? japanese;
  if (language != AppLanguage.ja && result == japanese) {
    final fragments = <String, Map<AppLanguage, String>>{
      '音量: ': {AppLanguage.en: 'Volume: ', AppLanguage.zhHans: '音量：', AppLanguage.zhHant: '音量：'},
      '再生時間：': {AppLanguage.en: 'Duration: ', AppLanguage.zhHans: '播放时长：', AppLanguage.zhHant: '播放時間：'},
      '最大 ': {AppLanguage.en: 'Max ', AppLanguage.zhHans: '最大 ', AppLanguage.zhHant: '最大 '},
      '秒': {AppLanguage.en: ' sec', AppLanguage.zhHans: '秒', AppLanguage.zhHant: '秒'},
      '所持チケット: ': {AppLanguage.en: 'Tickets: ', AppLanguage.zhHans: '持有门票：', AppLanguage.zhHant: '持有門票：'},
      '開催中のコンサート': {AppLanguage.en: 'Current Concerts', AppLanguage.zhHans: '正在举办的演唱会', AppLanguage.zhHant: '目前舉辦中的演唱會'},
      '残り': {AppLanguage.en: 'Remaining ', AppLanguage.zhHans: '剩余', AppLanguage.zhHant: '剩餘'},
      'ダウンロード確認': {AppLanguage.en: 'Download Confirmation', AppLanguage.zhHans: '下载确认', AppLanguage.zhHant: '下載確認'},
      'ファイル容量: ': {AppLanguage.en: 'File Size: ', AppLanguage.zhHans: '文件大小：', AppLanguage.zhHant: '檔案大小：'},
      '途中経過: ': {AppLanguage.en: 'Progress: ', AppLanguage.zhHans: '进度：', AppLanguage.zhHant: '進度：'},
      'チケットが足りません（必要: ': {AppLanguage.en: 'Not enough tickets (required: ', AppLanguage.zhHans: '门票不足（需要：', AppLanguage.zhHant: '門票不足（需要：'},
      ' モード': {AppLanguage.en: ' Mode', AppLanguage.zhHans: '模式', AppLanguage.zhHant: '模式'},
      '単発切替': {AppLanguage.en: 'Single', AppLanguage.zhHans: '单发切换', AppLanguage.zhHant: '單發切換'},
      '同時(15)': {AppLanguage.en: 'Multi (15)', AppLanguage.zhHans: '同时(15)', AppLanguage.zhHant: '同時(15)'},
      '自動タイマー': {AppLanguage.en: 'Auto Timer', AppLanguage.zhHans: '自动定时', AppLanguage.zhHant: '自動定時'},
      'DJモード': {AppLanguage.en: 'DJ Mode', AppLanguage.zhHans: 'DJ模式', AppLanguage.zhHant: 'DJ模式'},
      'マイボイス': {AppLanguage.en: 'My Voice', AppLanguage.zhHans: '我的声音', AppLanguage.zhHant: '我的聲音'},
      'コンサート': {AppLanguage.en: 'Concert', AppLanguage.zhHans: '演唱会', AppLanguage.zhHant: '演唱會'},
      '枚（コンサートは入場後1時間で期限が切れます）': {AppLanguage.en: ' (concert access expires 1 hour after entry)', AppLanguage.zhHans: '张（入场后1小时演唱会入场期限届满）', AppLanguage.zhHant: '張（入場後1小時演唱會入場期限屆滿）'},
      '録音': {AppLanguage.en: 'Record', AppLanguage.zhHans: '录音', AppLanguage.zhHant: '錄音'},
      '音声': {AppLanguage.en: 'Audio', AppLanguage.zhHans: '音频', AppLanguage.zhHant: '音訊'},
      '加工音': {AppLanguage.en: 'Processed Audio', AppLanguage.zhHans: '处理音频', AppLanguage.zhHant: '處理音訊'},
      '加工': {AppLanguage.en: 'Process', AppLanguage.zhHans: '处理', AppLanguage.zhHant: '處理'},
      '開始位置': {AppLanguage.en: 'Start', AppLanguage.zhHans: '开始位置', AppLanguage.zhHant: '開始位置'},
      '終了位置': {AppLanguage.en: 'End', AppLanguage.zhHans: '结束位置', AppLanguage.zhHant: '結束位置'},
      '再生区間': {AppLanguage.en: 'Playback Range', AppLanguage.zhHans: '播放区间', AppLanguage.zhHant: '播放區間'},
      '再生': {AppLanguage.en: 'Playback', AppLanguage.zhHans: '播放', AppLanguage.zhHant: '播放'},
      'ボタン枠': {AppLanguage.en: 'Button Slots', AppLanguage.zhHans: '按钮栏位', AppLanguage.zhHant: '按鈕欄位'},
      'ボタン': {AppLanguage.en: 'Button', AppLanguage.zhHans: '按钮', AppLanguage.zhHant: '按鈕'},
      'タブ': {AppLanguage.en: 'Tab', AppLanguage.zhHans: '标签页', AppLanguage.zhHant: '分頁'},
      '選択': {AppLanguage.en: 'Select', AppLanguage.zhHans: '选择', AppLanguage.zhHant: '選擇'},
      '削除': {AppLanguage.en: 'Delete', AppLanguage.zhHans: '删除', AppLanguage.zhHant: '刪除'},
      '保存': {AppLanguage.en: 'Save', AppLanguage.zhHans: '保存', AppLanguage.zhHant: '儲存'},
      '追加': {AppLanguage.en: 'Add', AppLanguage.zhHans: '添加', AppLanguage.zhHant: '新增'},
      '設定': {AppLanguage.en: 'Settings', AppLanguage.zhHans: '设置', AppLanguage.zhHant: '設定'},
      '区間': {AppLanguage.en: 'Range', AppLanguage.zhHans: '区间', AppLanguage.zhHant: '區間'},
      '範囲': {AppLanguage.en: 'Range', AppLanguage.zhHans: '范围', AppLanguage.zhHant: '範圍'},
      '広告': {AppLanguage.en: 'Ad', AppLanguage.zhHans: '广告', AppLanguage.zhHant: '廣告'},
      '購入': {AppLanguage.en: 'Purchase', AppLanguage.zhHans: '购买', AppLanguage.zhHant: '購買'},
      'ダウンロード': {AppLanguage.en: 'Download', AppLanguage.zhHans: '下载', AppLanguage.zhHant: '下載'},
      'チケット': {AppLanguage.en: 'Ticket', AppLanguage.zhHans: '门票', AppLanguage.zhHant: '門票'},
      '入場': {AppLanguage.en: 'Entry', AppLanguage.zhHans: '入场', AppLanguage.zhHant: '入場'},
      '更新': {AppLanguage.en: 'Renew', AppLanguage.zhHans: '更新', AppLanguage.zhHant: '更新'},
      '期限': {AppLanguage.en: 'Expiry', AppLanguage.zhHans: '期限', AppLanguage.zhHant: '期限'},
      '音量': {AppLanguage.en: 'Volume', AppLanguage.zhHans: '音量', AppLanguage.zhHant: '音量'},
      '自動': {AppLanguage.en: 'Auto', AppLanguage.zhHans: '自动', AppLanguage.zhHant: '自動'},
      'ランダム': {AppLanguage.en: 'Random', AppLanguage.zhHans: '随机', AppLanguage.zhHant: '隨機'},
      '停止': {AppLanguage.en: 'Stop', AppLanguage.zhHans: '停止', AppLanguage.zhHant: '停止'},
      'メニュー': {AppLanguage.en: 'Menu', AppLanguage.zhHans: '菜单', AppLanguage.zhHant: '選單'},
      '列数': {AppLanguage.en: 'Column Count', AppLanguage.zhHans: '列数', AppLanguage.zhHant: '欄數'},
      '選ぶ': {AppLanguage.en: 'Choose', AppLanguage.zhHans: '选择', AppLanguage.zhHant: '選擇'},
      '変更': {AppLanguage.en: 'Change', AppLanguage.zhHans: '更改', AppLanguage.zhHant: '變更'},
      '猫': {AppLanguage.en: 'Cat', AppLanguage.zhHans: '猫', AppLanguage.zhHant: '貓'},
      '犬': {AppLanguage.en: 'Dog', AppLanguage.zhHans: '狗', AppLanguage.zhHant: '狗'},
      'ねこ': {AppLanguage.en: 'Cat', AppLanguage.zhHans: '猫', AppLanguage.zhHant: '貓'},
      'いぬ': {AppLanguage.en: 'Dog', AppLanguage.zhHans: '狗', AppLanguage.zhHant: '狗'},
    };
    for (final entry in fragments.entries) {
      result = result.replaceAll(entry.key, entry.value[language] ?? entry.key);
    }
  }
  return result;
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
        '・着せ替えボタンは音量調整（およびボタン削除）が可能です。\n\n'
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
        '・通常系・DJモード・マイボイスモードでは名前を入力し、「広告で追加」または「購入で追加」でタブを増やせます（名前が空欄だと追加されません）。\n'
        '3. モード別のタブとボタン数\n'
        '・通常モード系は初期タブ「メイン展示」、DJモードは初期タブ「DJフロア1」、マイボイスモードは初期タブ「マイボイス1」です。\n'
        '・各モードのタブは独立しており、ボタン枠は広告や購入で最大20枠まで拡張できます。\n\n'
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
        '・削除したいボタンをタップしてチェックを入れます（複数選択してまとめて消せます）。\n\n'
        '3. 確認して削除する\n'
        '・選択後に削除実行を押すと確認ダイアログが表示され、「はい」を選ぶと選択した項目が削除されます。',
    imageAssets: [
      'assets/images/rule_0301.jpg',
    ],
  ),
  GuideRuleItem(
    number: 4,
    title: 'その4：マイボイスモード',
    summary: 'マイクで録音し、名前と再生区間を設定してボタンに登録',
    body:
        '1. マイボイスモードへの切り替え\n'
        '・上部のモードバーから「マイボイス」を選びます。\n\n'
        '2. 自分の声を録音\n'
        '・画面下部の「配置」を押し、ボタン名を入力して中央の録音ボタンを押すとマイク録音が始まります。\n'
        '・録音中に停止ボタンを押すと録音が終了します。録り直しもできます。\n\n'
        '3. 再生区間を設定して保存\n'
        '・録音後にシークバーと開始・終了位置を調整し、「保存」を押すとボタンとして登録されます。\n'
        '・登録したボタンはDJモードと同じ設定で、押している間の再生と指定時間再生を切り替えられます。',
    imageAssets: [],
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
    summary: '最大15個まで同時に繰り返し再生し、個別に停止または一括停止',
    body:
        '1. モードの切り替え方\n'
        '・上部のモードバーから「同時(15)」をタップして選択します（長押しでモード説明を確認できます）。\n\n'
        '2. 重ね再生の仕組み（最大15個まで・繰り返し再生）\n'
        '・複数のボタンを続けてタップすると、最大15個まで同時に重ねて繰り返し再生できます。\n\n'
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
    title: 'その10：コンサートモード',
    summary: 'チケットとZIPデータで期間限定コンサートを楽しむ',
    body:
        '1. コンサートへの入場\n'
        '・チケット売り場から広告でチケットを入手し、開催中のコンサートを選びます。\n'
        '・チケットに有効期限はありません。コンサートへの入場時に必要枚数を消費します。\n\n'
        '2. コンサートデータのダウンロード\n'
        '・コンサートごとのZIPデータをダウンロードすると、専用背景・ステージ映像・楽曲ボタンが利用できます。\n'
        '・通信が中断した場合は、完了済みのデータを残して続きから再開できます。\n\n'
        '3. ステージと楽曲を楽しむ\n'
        '・楽曲ボタンをタップすると再生とボタン表示が切り替わります。\n'
        '・ステージ映像の表示・非表示も切り替えられます。開催終了後は対象のコンサートデータが消去されます。',
    imageAssets: [],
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
              '- Standard, DJ, and My Voice tabs expand up to 20 button slots.\n\n'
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
          summary: 'Select multiple buttons to delete together',
          body:
              '1. Enter Select Delete Mode\n'
              '- Tap "Select Del" to enter selection mode.\n\n'
              '2. Choose Items\n'
              '- Tap buttons to check them.\n\n'
              '3. Confirm Deletion\n'
              '- Tap the delete count button and confirm to delete selected items.',
          imageAssets: ['assets/images/rule_0301.jpg'],
        ),
        GuideRuleItem(
          number: 4,
          title: 'Rule 4: My Voice Mode',
          summary: 'Record your voice, set a playback range, and save it as a button',
          body:
              '1. Open My Voice Mode\n'
              '- Select My Voice from the top mode bar, then tap "Place".\n\n'
              '2. Record Your Voice\n'
              '- Enter a button name and tap the microphone button to start recording. Tap Stop to finish; you can record again.\n\n'
              '3. Set the Range and Save\n'
              '- Adjust the seek bar and start/end positions, then save the recording as a button. My Voice buttons use the same playback settings as DJ Mode.',
          imageAssets: [],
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
          title: 'Rule 6: Multi Mode (15)',
          summary: 'Loop up to 15 sounds simultaneously',
          body:
              '1. Layering\n'
              '- Tap up to 15 buttons to layer and loop sounds simultaneously.\n\n'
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
          title: 'Rule 10: Concert Mode',
          summary: 'Enter concerts with tickets and download ZIP packs',
          body:
              '1. Tickets\n'
              '- Watch an ad to earn a 3-day ticket (1 ticket consumed per entry).\n\n'
              '2. Concert Data\n'
              '- Download the concert ZIP to use its stage, background, and music buttons.\n'
              '- Concert data is removed when the event ends; purchased costumes remain.',
          imageAssets: [],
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
          summary: '批量勾选多个按钮进行删除',
          body:
              '1. 点击“选择删除”进入选择模式。\n'
              '2. 勾选需要删除的项目，再次点击按钮确认即可批量删除。',
          imageAssets: ['assets/images/rule_0301.jpg'],
        ),
        GuideRuleItem(
          number: 4,
          title: '第4条：我的声音模式',
          summary: '录制自己的声音并设置区间，保存为播放按钮',
          body:
              '1. 从模式栏选择“我的声音”，再点击“配置”。\n'
              '2. 输入按钮名称，点击麦克风开始录音，再点击停止；也可以重新录制。\n'
              '3. 调整播放位置和开始、结束区间后保存为按钮。播放设置与DJ模式相同。',
          imageAssets: [],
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
          title: '第6条：同时模式(15)',
          summary: '最多同时循环叠加播放15个声音',
          body: '连续点击按钮最多可同时循环叠加播放15个声音，再次点击可单独停止，或点“停止”全部停止。',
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
          title: '第10条：演唱会模式',
          summary: '使用门票进入限时演唱会并下载ZIP数据',
          body: '观看广告获得3日门票，入场消耗1张。下载演唱会ZIP后即可使用专属背景、舞台影像与音乐按钮；活动结束后数据会清除。',
          imageAssets: [],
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
          title: '第4條：我的聲音模式',
          summary: '錄製自己的聲音並設定區間，儲存為播放按鈕',
          body:
              '1. 從模式列選擇「我的聲音」，再點擊「配置」。\n'
              '2. 輸入按鈕名稱，點擊麥克風開始錄音，再點擊停止；也可以重新錄製。\n'
              '3. 調整播放位置與開始、結束區間後儲存為按鈕。播放設定與DJ模式相同。',
          imageAssets: [],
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
          title: '第6條：同時模式(15)',
          summary: '最多同時循環疊加播放15個聲音',
          body: '連續點擊按鈕最多可同時循環疊加15個聲音，再次點擊可單獨停止，或點「停止」全部停止。',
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
          title: '第10條：演唱會模式',
          summary: '使用門票進入限時演唱會並下載ZIP資料',
          body: '觀看廣告取得3日門票，入場消耗1張。下載演唱會ZIP後即可使用專屬背景、舞台影像與音樂按鈕；活動結束後資料會清除。',
          imageAssets: [],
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
            b: 'Tabs are completely separate across Standard Modes (Single/Multi/Timer), DJ Mode, and My Voice Mode.\nSlots and purchases do not carry over between modes or tabs.',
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
            b: '普通模式（单发/同时/定时器）、DJ模式与我的声音模式的标签完全独立，栏位与购买记录不跨模式继承。',
          ),
          (
            t: '3. 无需注册账号',
            b: '无需单独注册应用账号，所有购买均通过 Google Play 账号安全管理。',
          ),
          (
            t: '4. 重装与本地数据说明',
            b: '使用同一 Google 账号可恢复商店购买记录。\n※但保存在本机的我的声音录音与按钮配置等本地数据在卸载重装或换机时不会自动恢复。',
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
            b: '一般模式（單發/同時/定時器）、DJ模式與我的聲音模式的分頁完全獨立，欄位與購買記錄不跨模式繼承。',
          ),
          (
            t: '3. 無需註冊帳號',
            b: '無需單獨註冊應用程式帳號，所有購買均透過 Google Play 帳號安全管理。',
          ),
          (
            t: '4. 重裝與本機資料說明',
            b: '使用同一 Google 帳號可恢復商店購買記錄。\n※但儲存在本機的我的聲音錄音與按鈕配置等本機資料在解除安裝或換機時不會自動恢復。',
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
            b: '本アプリは「通常系モード（単発・同時・タイマー）」「DJモード」「マイボイスモード」でタブが完全に分かれています。\n・別モード・別タブへの枠や購入の引き継ぎはありません。\n・枠拡張やタブ追加は各モード・タブごとに個別購入（または広告視聴）が必要となります。',
          ),
          (
            t: '3. アカウント登録不要（Googleアカウント前提）',
            b: 'アプリ独自の会員登録やログインは一切不要です。\nGoogle Play アカウントを通じて安全に課金や購入管理が行われますので、アプリ起動後すぐにご利用いただけます。',
          ),
          (
            t: '4. 再DL・機種変時の購入履歴とローカルデータ',
            b: 'ストアでの購入履歴は同じ Google アカウントで復元可能です。\n※ただし端末内に保存されたマイボイス録音やボタン配置などのローカルデータは、アプリの再インストールや機種変更時に自動復元されません。',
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
          // SHOPはVOICE / SONGで分けず、選択中タブのボタンを一括表示する。
          final shopItems = controller.shopItemsForAnimal(selectedAnimal);

          Widget buildShopImage(String path) {
            if (path.startsWith('assets/')) {
              return Image.asset(path, fit: BoxFit.contain, gaplessPlayback: true,
                errorBuilder: (_, __, ___) => const Icon(Icons.pets, color: Color(0xFFFF2A85), size: 30));
            }
            return Image.file(File(path), fit: BoxFit.contain, gaplessPlayback: true,
              errorBuilder: (_, __, ___) => const Icon(Icons.pets, color: Color(0xFFFF2A85), size: 30));
          }

          Widget buildShopCard(CostumeItemModel item) {
            final owned = controller.isCostumeOwned(item.id);
            final remainPreview = controller.remainingPreviewCount(item.id);
            final isPlayingThis = controller.previewingItemId == item.id;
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
                        child: buildShopImage(
                          isPlayingThis ? item.activeAssetPath : item.normalAssetPath,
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
                                try {
                                  if (item.animalId.startsWith('concert_')) {
                                    await controller.purchaseConcertCostumeItem(item);
                                  } else {
                                    await controller.purchaseCostumeItem(item.id);
                                  }
                                  if (sCtx.mounted) setLocal(() {});
                                } catch (e) {
                                  if (sCtx.mounted) {
                                    showCenterFrontNotice(sCtx, '購入データを保存できませんでした: $e', seconds: 3);
                                  }
                                }
                              }
                            },
                      child: Text(
                        owned ? '所持済' : '￥${item.priceYen}',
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
                  localizeUiText(controller.appLanguage, sectionTitle),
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
            title: Text(localizeUiText(controller.appLanguage, '着せ替え SHOP（猫ボタンタップで試聴）')),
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
                            label: Text(localizeUiText(controller.appLanguage, tabInfo.label)),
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
                          buildThreeColumnSection('ボタン（${shopItems.length}件）', shopItems),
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
                child: Text(localizeUiText(controller.appLanguage, '閉じる')),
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
  String _tx(String japanese) => localizeUiText(controller.appLanguage, japanese);
  late final MuseumController controller;
  late final bool _ownsController;
  late final AnimationController _shakeController;
  late final AnimationController _glitchController;
  int _lastSeenGlitchNonce = 0;
  VideoPlayerController? _concertVideoController;
  String? _concertVideoSourcePath;
  final KpWallet _kpWallet = KpWallet();
  bool _showKpScreen = false;
  int _kpSelectedTabForHeader = 0;
  late final AnimationController _kpSpendCottonController;
  int _kpSpendCottonCount = 0;
  int _kpSpendCottonStartBalance = 0;
  int _kpSpendCottonColorIndex = 0;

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
    _kpSpendCottonController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))
      ..addStatusListener((status) { if (status == AnimationStatus.completed && mounted) setState(() => _kpSpendCottonCount = 0); });
    controller.addListener(_onControllerUpdated);
    _kpWallet.addListener(_onKpWalletUpdated);
    unawaited(_initializeKpServices());
    if (_ownsController) {
      controller.init();
    } else if (mounted) {
      setState(() {});
    }
  }


  Future<void> _initializeKpServices() async {
    try {
      await MobileAds.instance.initialize();
    } catch (_) {}
    try {
      await _kpWallet.init();
    } catch (_) {}
  }

  void _onKpWalletUpdated() {
    if (_kpWallet.lastDelta < 0) {
      _kpSpendCottonCount = -_kpWallet.lastDelta;
      _kpSpendCottonStartBalance = _kpWallet.lastChangeStartBalance;
      _kpSpendCottonColorIndex = _kpWallet.lastChangeColorIndex;
      _kpSpendCottonController.forward(from: 0);
      _kpWallet.lastDelta = 0;
    }
    if (_kpWallet.tabCount > 0 && _kpSelectedTabForHeader >= _kpWallet.tabCount) {
      _kpSelectedTabForHeader = _kpWallet.tabCount - 1;
    }
    _kpWallet.selectedTabIndex = _kpSelectedTabForHeader;
    if (mounted) setState(() {});
  }

  void _openKpScreen() {
    setState(() => _showKpScreen = true);
  }

  Future<void> _playConcertVideoForButton() async {
    // ボタン専用MP4がなければ、concert_stage_01～10.mp4を既定映像として使う。
    final path = controller.activeConcertVideoPath ??
        controller.activeConcertStageVideoPath;
    // 同じ動画の初期化中も二重生成しない。
    if (path == _concertVideoSourcePath) return;
    _concertVideoSourcePath = path;
    final old = _concertVideoController;
    _concertVideoController = null;
    if (mounted) setState(() {});
    if (old != null) await old.dispose();
    if (path == null || path.isEmpty) return;

    final next = VideoPlayerController.file(
      File(path),
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
    );
    _concertVideoController = next;
    try {
      await next.initialize();
      await next.setVolume(0.0);
      await next.setLooping(true);
      if (!mounted || !identical(_concertVideoController, next)) {
        await next.dispose();
        return;
      }
      await next.play();
      if (mounted) setState(() {});
    } catch (_) {
      if (identical(_concertVideoController, next)) {
        _concertVideoController = null;
        _concertVideoSourcePath = null;
      }
      await next.dispose();
      if (mounted) setState(() {});
    }
  }

  Future<void> _onConcertButtonPressed(SoundButtonModel button) async {
    // コントローラー通知から、紐付け動画または既定ステージ動画へ切り替える。
    await controller.onConcertButtonTapped(button);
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
        _concertVideoController?.pause();
      } else if (!controller.isExplicitBackgroundRequested) {
        controller.stopAllPlayback();
        controller.stopPreviewPlayback();
      }
    }
  }

  void _onControllerUpdated() {
    if (controller.currentMode == PlayMode.concert) {
      final desiredVideoPath = controller.activeConcertVideoPath ??
          controller.activeConcertStageVideoPath;
      if (desiredVideoPath != _concertVideoSourcePath) {
        unawaited(_playConcertVideoForButton());
      }
    } else if (_concertVideoController != null || _concertVideoSourcePath != null) {
      final oldVideo = _concertVideoController;
      _concertVideoController = null;
      _concertVideoSourcePath = null;
      if (oldVideo != null) unawaited(oldVideo.dispose());
    }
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
    _kpWallet.removeListener(_onKpWalletUpdated);
    _kpWallet.dispose();
    final concertVideo = _concertVideoController;
    _concertVideoController = null;
    if (concertVideo != null) unawaited(concertVideo.dispose());
    if (_ownsController) {
      controller.dispose();
    }
    _shakeController.dispose();
    _glitchController.dispose();
    _kpSpendCottonController.dispose();
    super.dispose();
  }

  String _modeLabel(PlayMode mode) {
    switch (mode) {
      case PlayMode.single:
        return '単発切替';
      case PlayMode.multi:
        return '同時(15)';
      case PlayMode.autoTimer:
        return '自動タイマー';
      case PlayMode.dj:
        return 'DJモード';
      case PlayMode.myVoice:
        return 'マイボイス';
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
              ? 'Multi Mode (15): Loops up to 15 sounds simultaneously.'
              : '同时模式(15)：最多可同时循环叠加播放15个声音。';
        case PlayMode.autoTimer:
          return lang == AppLanguage.en
              ? 'Auto Timer Mode: Automatically plays buttons by interval (3s–120s) or Play-to-End with Random, Sequential, or Single Repeat.'
              : '自动定时器模式：按设定间隔（3秒～120秒）或播放至结束位置自动切换播放。';
        case PlayMode.dj:
          return lang == AppLanguage.en
              ? 'DJ Mode: Supports Hold playback while touched and Timed overlay playback when tapped or slid across.'
              : 'DJ模式：支持按住发声与触摸后定时叠加播放，适合滑动演奏。';
        case PlayMode.myVoice:
          return lang == AppLanguage.en
              ? 'My Voice Mode: Record your voice and assign it to playback buttons.'
              : '我的声音模式：录制自己的声音并设置为播放按钮。';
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
        return '最大15個までの音声を同時に繰り返し重ねて再生できます。複数のSEやボイスを組み合わせて鳴らしたい時に最適です。';
      case PlayMode.autoTimer:
        return '設定した間隔（3秒〜120秒）ごとに自動再生を行います。右のボタンで「ランダム」「巡回」「1曲リピート」を切り替えられます（長押しで説明）。';
      case PlayMode.dj:
        return '押している間だけ鳴るホールド再生と、タッチ後に指定時間ぶん独立して重ね再生できるDJボタンで演奏できるモードです。';
      case PlayMode.myVoice:
        return 'マイクで自分の声を録音し、再生区間を設定してボタンに登録・再生できるモードです。DJモードと同じ時間指定再生にも対応します。';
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
                _tx(title),
                style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          _tx(description),
          style: const TextStyle(fontSize: 13.5, height: 1.6, color: Colors.white70),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF00F0FF),
              foregroundColor: Colors.black,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: Text(_tx('OK'), style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildAutoTimerBar() {
    final pattern = controller.autoTimerPattern;
    final interval = controller.autoIntervalSec;
    final playToEnd = controller.autoTimerPlayToEnd;

    Widget timerControl({required IconData icon, required String label, required VoidCallback onPressed, required VoidCallback onLongPress, Color color = Colors.white70, int flex = 1}) {
      return Expanded(
        flex: flex,
        child: GestureDetector(
          onLongPress: onLongPress,
          child: SizedBox(
          height: 40,
          child: OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: color,
              side: BorderSide(color: color.withOpacity(0.65)),
              padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 13),
                const SizedBox(width: 2),
                Flexible(
                  child: Text(_tx(label), textAlign: TextAlign.center, maxLines: 2, softWrap: true, overflow: TextOverflow.clip,
                    style: const TextStyle(fontSize: 8.5, height: 1.0, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          ),
        ),
      );
    }

    return Row(
      children: [
        timerControl(
          flex: playToEnd ? 2 : 1,
          icon: playToEnd ? Icons.repeat_on : Icons.timer_outlined,
          label: playToEnd ? '終了位置\nまで再生' : '自動\n間隔',
          color: playToEnd ? const Color(0xFFFFD166) : const Color(0xFF00F0FF),
          onPressed: () => unawaited(controller.toggleAutoTimerPlayToEnd()),
          onLongPress: () => _showControlDescriptionDialog(
            title: playToEnd ? '終了位置まで再生' : '自動間隔',
            description: playToEnd ? 'ONにすると、各ボタンを開始位置から終了位置まで再生します。' : '設定した秒数ごとに自動で次の音声を再生します。タップで終了位置まで再生に切り替えられます。',
          ),
        ),
        if (!playToEnd) ...[
        const SizedBox(width: 3),
        timerControl(
          icon: Icons.schedule,
          label: '$interval秒\n設定',
          onPressed: () {
            showMenu<int>(
              context: context,
              position: const RelativeRect.fromLTRB(100, 100, 100, 100),
              items: [3, 5, 10, 15, 20, 30, 60, 120]
                  .map((value) => PopupMenuItem<int>(value: value, child: Text(_tx('$value秒'))))
                  .toList(),
            ).then((value) {
              if (value != null) unawaited(controller.setAutoIntervalSec(value));
            });
          },
          onLongPress: () => _showControlDescriptionDialog(
            title: '自動間隔の時間設定',
            description: '自動再生する間隔を3秒から120秒まで選べます。',
          ),
        ),
        ],
        const SizedBox(width: 3),
        timerControl(
          icon: _autoTimerPatternIcon(pattern),
          label: pattern == AutoTimerPattern.random ? 'ラン\nダム' : (pattern == AutoTimerPattern.sequential ? '巡回' : '1曲\nリピート'),
          onPressed: () => unawaited(controller.cycleAutoTimerPattern()),
          onLongPress: () => _showControlDescriptionDialog(
            title: _autoTimerPatternLabel(pattern),
            description: _autoTimerPatternDescription(pattern),
          ),
        ),
      ],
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
      case PlayMode.myVoice:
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
            title: Text(_tx('選択削除の確認')),
            content: Text(_tx('選択削除を中止しますか？')),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(_tx('いいえ')),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(_tx('はい')),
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
            title: Text(_tx('選択削除の確認')),
            content: Text(_tx([
              '選択した $count 件を削除しますか？',
              if (controller.selectedDeleteIncludesMyVoicePlacements)
                '選択したマイボイスのうち他モードにも配置されているボタンは、他モード側の配置も削除されます。',
            ].join('\n\n'))),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(_tx('いいえ')),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(_tx('はい')),
              ),
            ],
          ),
        ),
      );
      if (confirmed == true) {
        await controller.executeSelectionDelete();
        _showBriefToast(_tx('$count件削除しました'), seconds: 2);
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
              child: Text(_tx('${_modeLabel(mode)} モード'),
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
            child: Text(_tx('OK')),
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
              child: Text(_tx('自動タイマー：${_autoTimerPatternLabel(pattern)}'),
                style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(_tx('${_autoTimerPatternDescription(pattern)}\n\n※ 切り替えを押すと再生中の音は止まり、そのあと押したボタンから適用されます。'),
          style: const TextStyle(fontSize: 13, height: 1.6, color: Colors.white70),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF00F0FF),
              foregroundColor: Colors.black,
            ),
            onPressed: () => Navigator.pop(ctx),
            child: Text(_tx('OK'), style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _showAppGuideDialog() async {
    if (!await _handleSelectionDeleteOnScreenSwitch()) return;
    final lang = controller.appLanguage;
    GuideRuleItem? selectedRule;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (sCtx, setLocal) => AlertDialog(
        backgroundColor: const Color(0xFF151522),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: Color(0xFF00F0FF), width: 1.2)),
        title: Text(selectedRule == null ? _tx('基本的な遊び方') : selectedRule!.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: SizedBox(width: double.maxFinite, child: selectedRule == null
          ? Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_tx('・ここに配置で好きな音声を展示'), style: TextStyle(fontSize: 13, height: 1.8)),
              Text(_tx('・長押しで各説明が表示されます'), style: TextStyle(fontSize: 13, height: 1.8)),
              Text(_tx('・ダブルタップでタブやボタンの名称変更'), style: TextStyle(fontSize: 13, height: 1.8)),
            ])
          : SingleChildScrollView(child: Text(selectedRule!.body, style: const TextStyle(fontSize: 13, height: 1.6, color: Colors.white70)))),
        actions: selectedRule == null ? [
          TextButton.icon(onPressed: () { Navigator.pop(ctx); Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => GuideRuleListPage(language: lang))); }, icon: const Icon(Icons.menu_book, size: 16), label: Text(_tx('詳細ガイド'))),
          TextButton.icon(onPressed: () async { Navigator.pop(ctx); await _returnToTitleScreen(); }, icon: const Icon(Icons.home, size: 16), label: Text(_tx('タイトルへ'))),
          FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(_tx('閉じる'))),
        ] : [
          TextButton(onPressed: () => setLocal(() => selectedRule = null), child: Text(_tx('戻る'))),
          FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(_tx('閉じる'))),
        ],
      )),
    );
  }

  Future<void> _showRenameTabDialog(LabelModel tab) async {
    if (controller.isSelectionDeleteMode) {
      _showBriefToast(_tx('選択削除中です。'), seconds: 2);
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
          title: Text(_tx('タブ名を変更')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: _tx('例: #ねこ# や いや#ねこ#し'),
                ),
              ),
              const SizedBox(height: 8),
              Text(_tx('※ #...# で囲んだ文字は表示から消えます。\n※ #ねこ# を含めると背景が猫背景に変わります。'),
                style: TextStyle(fontSize: 11.5, color: Colors.white60, height: 1.4),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(_tx('キャンセル')),
            ),
            FilledButton(
              onPressed: () {
                final raw = nameCtrl.text;
                if (raw.trim().isEmpty) return;
                controller.renameTab(tab.id, raw);
                Navigator.pop(ctx);
              },
              child: Text(_tx('変更')),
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
    await _showKpButtonSlotPurchaseDialog();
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
              title: Text(_tx('広告再生中（モック）')),
              content: Text(_tx('残り $secLeft 秒...\n（※広告SDK連携時に差し替え可能な処理です）'),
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
      _showBriefToast(_tx('選択削除中です。'), seconds: 2);
      return;
    }
    final nameCtrl = TextEditingController();
    int tabQuantity = 1;
    int extraSlots = 0;
    final isDj = controller.currentMode == PlayMode.dj;
    final isMyVoice = controller.currentMode == PlayMode.myVoice;
    final choice = await showDialog<({String name, int tabs, int slots})>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setLocal) => AlertDialog(
        backgroundColor: const Color(0xFF151522),
        title: Text(isMyVoice ? 'マイボイス専用タブを追加' : (isDj ? 'DJ専用タブを追加' : '新しいタブを追加')),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nameCtrl, autofocus: true, decoration: InputDecoration(hintText: isMyVoice ? '例: 自分の声A' : (isDj ? '例: 鍵盤セットA' : '例: #ねこ# や ボス戦'))),
          const SizedBox(height: 12),
          Row(children: [const Expanded(child: Text('追加タブ数')), DropdownButton<int>(value: tabQuantity, items: [for (int i=1;i<=5;i++) DropdownMenuItem(value:i, child:Text('$i'))], onChanged:(v)=>setLocal(()=>tabQuantity=v??1))]),
          Row(children: [const Expanded(child: Text('追加ボタン枠数')), DropdownButton<int>(value: extraSlots, items: [for (int i=0;i<=20;i++) DropdownMenuItem(value:i, child:Text('$i'))], onChanged:(v)=>setLocal(()=>extraSlots=v??0))]),
          Align(alignment: Alignment.centerRight, child: Text('合計 ${tabQuantity * 10 + extraSlots * 10} KP', style: const TextStyle(color: Color(0xFFFFD66B), fontWeight: FontWeight.bold))),
        ]),
        actions: [
          TextButton(onPressed:()=>Navigator.pop(ctx), child:Text(_tx('キャンセル'))),
          FilledButton(onPressed: nameCtrl.text.trim().isEmpty ? null : ()=>Navigator.pop(ctx,(name:nameCtrl.text.trim(),tabs:tabQuantity,slots:extraSlots)), child:const Text('購入へ')),
        ],
      )),
    );
    if (choice == null || !mounted) return;
    final total = choice.tabs * 10 + choice.slots * 10;
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF151522), title: const Text('購入確認'),
      content: Text('タブ ${choice.tabs}個：${choice.tabs * 10} KP\nボタン枠 ${choice.slots}個：${choice.slots * 10} KP\n合計：$total KP\n所持：${_kpWallet.balance} KP'),
      actions: [TextButton(onPressed:()=>Navigator.pop(ctx,false), child:const Text('キャンセル')), FilledButton(onPressed:()=>Navigator.pop(ctx,true), child:const Text('購入'))],
    ));
    if (confirmed != true || !mounted) return;
    if (_kpWallet.balance < total) { _showBriefToast('KPが不足しています。', seconds: 2); return; }
    await _kpWallet.spend(total);
    for (int i=0;i<choice.tabs;i++) {
      await controller.addLabelWithKpPurchase(name: choice.tabs == 1 ? choice.name : '${choice.name}${i+1}');
    }
    if (choice.slots > 0) await controller.purchaseExtraButtonSlots(choice.slots);
  }

  Future<void> _showKpButtonSlotPurchaseDialog() async {
    if (controller.currentMode == PlayMode.concert || controller.isSelectionDeleteMode) return;
    final remaining = 20 - controller.currentLabel.maxButtons;
    if (remaining <= 0) { _showBriefToast('このタブは最大20枠です。', seconds: 2); return; }
    int quantity = 1;
    final selected = await showDialog<int>(context: context, builder: (ctx) => StatefulBuilder(builder: (ctx,setLocal)=>AlertDialog(
      backgroundColor: const Color(0xFF151522), title: const Text('ボタン枠を購入'),
      content: Column(mainAxisSize: MainAxisSize.min, children:[
        Text('追加できる枠：最大$remaining個'),
        DropdownButton<int>(value:quantity, isExpanded:true, items:[for(int i=1;i<=remaining;i++) DropdownMenuItem(value:i,child:Text('$i個'))], onChanged:(v)=>setLocal(()=>quantity=v??1)),
        Text('合計：${quantity*10} KP', style: const TextStyle(color: Color(0xFFFFD66B),fontWeight:FontWeight.bold)),
      ]),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('キャンセル')),FilledButton(onPressed:()=>Navigator.pop(ctx,quantity),child:const Text('購入へ'))],
    )));
    if(selected==null || !mounted) return;
    final total=selected*10;
    final confirmed=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      backgroundColor:const Color(0xFF151522),title:const Text('購入確認'),
      content:Text('ボタン枠 $selected個\n合計 $total KP\n所持 ${_kpWallet.balance} KP'),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('キャンセル')),FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('購入'))],
    ));
    if(confirmed!=true || !mounted) return;
    if(_kpWallet.balance<total){_showBriefToast('KPが不足しています。',seconds:2);return;}
    await _kpWallet.spend(total);
    await controller.purchaseExtraButtonSlots(selected);
  }

  Future<CostumeItemModel?> _pickOwnedCostumeDialog() async {
    final availableAnimalTabs = controller.costumeAnimalTabs;
    final animalTabs = [
      ...availableAnimalTabs.where((tab) => tab.animalId == 'cat'),
      (animalId: 'my_voice', label: 'マイボイス'),
      ...availableAnimalTabs.where((tab) => tab.animalId == 'concert_purchased'),
    ];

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
            final allVoiceItems = selectedAnimal == 'my_voice'
                ? controller.myVoiceCostumeItems
                : controller.shopItemsForAnimal(
                    selectedAnimal,
                    category: CostumeCategory.voice,
                  );
            final allSongItems = selectedAnimal == 'my_voice'
                ? <CostumeItemModel>[]
                : controller.shopItemsForAnimal(
                    selectedAnimal,
                    category: CostumeCategory.song,
                  );

            final voiceItems = ownedOnly
                ? allVoiceItems
                    .where((item) => item.animalId == 'my_voice' || controller.isCostumeOwned(item.id))
                    .toList()
                : allVoiceItems;
            final songItems = ownedOnly
                ? allSongItems
                    .where((item) => controller.isCostumeOwned(item.id))
                    .toList()
                : allSongItems;

            Widget buildSelectCard(CostumeItemModel item) {
              final owned = item.animalId == 'my_voice' || controller.isCostumeOwned(item.id);
              final isPlayingThis = controller.previewingItemId == item.id;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () async {
                  await controller.previewAudio(
                    filePath: item.assetPath,
                    isAsset: item.isAsset,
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
                          child: (isPlayingThis ? item.activeAssetPath : item.normalAssetPath).startsWith('assets/')
                              ? Image.asset(
                                  isPlayingThis ? item.activeAssetPath : item.normalAssetPath,
                                  fit: BoxFit.contain,
                                  gaplessPlayback: true,
                                  errorBuilder: (_, __, ___) => const Icon(Icons.pets, color: Color(0xFFFF2A85), size: 30),
                                )
                              : Image.file(
                                  File(isPlayingThis ? item.activeAssetPath : item.normalAssetPath),
                                  fit: BoxFit.contain,
                                  gaplessPlayback: true,
                                  errorBuilder: (_, __, ___) => const Icon(Icons.pets, color: Color(0xFFFF2A85), size: 30),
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
                          item.animalId == 'my_voice' ? '使用可能' : (owned ? '購入済' : '未購入'),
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
                  Text(_tx('着せ替えボタンの選択')),
                  SizedBox(height: 6),
                  Text(_tx('(※)ダブルタップで選択出来ます。'),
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
                              label: Text(localizeUiText(controller.appLanguage, tabInfo.label)),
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
                            Text(_tx('購入済のみ表示'),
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
                          ? Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: Center(
                                child: Text(_tx('購入済みのボタンがありません'),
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
                  child: Text(_tx('キャンセル')),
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
    String? deleteWarning,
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
                    title: Text(_tx('指定時間再生')),
                    subtitle: Text(
                      isTimed
                          ? 'ON：設定時間だけ再生'
                          : 'OFF：押している間だけ再生',
                    ),
                    value: isTimed,
                    onChanged: (v) {
                      setLocal(() => isTimed = v);
                    },
                  ),
                  const SizedBox(height: 6),
                ],
                Text(_tx('音量: ${(vol * 100).round()}%')),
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
                              title: Text(_tx('ボタンの削除')),
                              content: Text(_tx([
                                 '「$dialogTitle」を削除しますか？',
                                 if (deleteWarning != null && deleteWarning.isNotEmpty) deleteWarning,
                               ].join('\n\n'))),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(cCtx, false),
                                  child: Text(_tx('キャンセル')),
                                ),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.redAccent,
                                  ),
                                  onPressed: () => Navigator.pop(cCtx, true),
                                  child: Text(_tx('削除する')),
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
                      label: Text(_tx('このボタンを削除')),
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, 'cancel'),
                child: Text(_tx('キャンセル')),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, 'save'),
                child: Text(_tx('保存')),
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

  Future<void> _showMyVoiceRecordingDialog() async {
    if (controller.isSelectionDeleteMode) {
      _showBriefToast(_tx('選択削除中です。'), seconds: 2);
      return;
    }
    if (controller.currentLabel.remainingButtons <= 0) {
      await _showAdOrPurchaseButtonsDialog();
      return;
    }

    final recorder = AudioRecorder();
    final titleCtrl = TextEditingController(
      text: 'マイボイス${controller.currentLabel.buttons.length + 1}',
    );
    String? recordedPath;
    String? processedPath;
    bool isRecording = false;
    bool isBusy = false;
    int durationMs = 0;
    double startSec = 0;
    double endSec = 0;
    double playheadSec = 0;
    Timer? seekPreviewTimer;
    Timer? recordingTicker;
    final recordingClock = Stopwatch();
    bool allowRecordingDialogPop = false;

    void scheduleVoicePreview(double fromSec, double toSec) {
      final path = recordedPath;
      if (path == null) return;
      seekPreviewTimer?.cancel();
      seekPreviewTimer = Timer(const Duration(milliseconds: 140), () {
        final totalSec = max<double>(0.1, durationMs / 1000.0);
        final safeFrom = fromSec.clamp(0.0, max<double>(0.0, totalSec - 0.1)).toDouble();
        final safeTo = toSec.clamp(safeFrom + 0.1, totalSec).toDouble();
        unawaited(controller.previewAudio(
          filePath: path,
          isAsset: false,
          seekMs: (safeFrom * 1000).round(),
          volume: 1.0,
          durationMs: max<int>(100, ((safeTo - safeFrom) * 1000).round()),
        ));
      });
    }

    Future<void> removeTake() async {
      final path = recordedPath;
      final effectPath = processedPath;
      recordedPath = null;
      processedPath = null;
      for (final item in <String?>[path, effectPath]) {
        if (item == null) continue;
        try {
          final f = File(item);
          if (await f.exists()) await f.delete();
        } catch (_) {}
        if (item == effectPath) {
          try { final sidecar = File('$item.settings.json'); if (await sidecar.exists()) await sidecar.delete(); } catch (_) {}
        }
      }
      durationMs = 0;
      startSec = 0;
      endSec = 0;
      playheadSec = 0;
      recordingClock.reset();
      recordingTicker?.cancel();
    }

    Future<bool> confirmDiscardTake(String action) async {
      if (recordedPath == null && processedPath == null) return true;
      final answer = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
        title: Text(_tx('録音データの削除確認')),
        content: Text(_tx('$actionすると、現在の録音音声と加工音が削除されます。よろしいですか？')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(_tx('戻る'))),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(_tx('削除して続行'))),
        ],
      ));
      return answer == true;
    }

    Future<void> startTake(StateSetter setLocal) async {
      if (isBusy || isRecording) return;
      if (recordedPath != null || processedPath != null) {
        final confirmed = await confirmDiscardTake('再録音');
        if (!confirmed) return;
      }
      isBusy = true;
      try {
        await controller.stopAllPlayback();
        await controller.stopPreviewPlayback();
        seekPreviewTimer?.cancel();
        final allowed = await recorder.hasPermission();
        if (!allowed) {
          _showBriefToast(_tx('マイクの使用が許可されていません。'), seconds: 3);
          return;
        }
        await removeTake();
        final dir = await getApplicationDocumentsDirectory();
        final voiceDir = Directory('${dir.path}/my_voice');
        if (!await voiceDir.exists()) await voiceDir.create(recursive: true);
        final path = '${voiceDir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.wav';
        await recorder.start(
          const RecordConfig(
            encoder: AudioEncoder.wav,
            sampleRate: 44100,
            numChannels: 1,
          ),
          path: path,
        );
        recordedPath = path;
        isRecording = true;
        recordingClock
          ..reset()
          ..start();
        recordingTicker?.cancel();
        recordingTicker = Timer.periodic(const Duration(milliseconds: 250), (_) {
          if (mounted && isRecording) setLocal(() {});
        });
        if (mounted) setLocal(() {});
      } catch (e) {
        _showBriefToast(_tx('録音を開始できませんでした: $e'), seconds: 3);
      } finally {
        isBusy = false;
      }
    }

    Future<void> stopTake(StateSetter setLocal) async {
      if (!isRecording || isBusy) return;
      isBusy = true;
      try {
        recordingClock.stop();
        recordingTicker?.cancel();
        recordingTicker = null;
        final path = await recorder.stop();
        isRecording = false;
        recordedPath = path ?? recordedPath;
        if (recordedPath != null && recordedPath!.isNotEmpty) {
          final probe = AudioPlayer();
          try {
            await probe.setFilePath(recordedPath!);
            durationMs = probe.duration?.inMilliseconds ?? 0;
          } finally {
            await probe.dispose();
          }
          if (durationMs > 0) {
            startSec = 0;
            endSec = durationMs / 1000.0;
            playheadSec = 0;
          }
        }
        if (mounted) setLocal(() {});
      } catch (e) {
        isRecording = false;
        _showBriefToast(_tx('録音を終了できませんでした: $e'), seconds: 3);
      } finally {
        isBusy = false;
      }
    }

    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: allowRecordingDialogPop,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop || allowRecordingDialogPop || isBusy) return;
          if (isRecording) {
            try {
              final stoppedPath = await recorder.stop();
              recordedPath = stoppedPath ?? recordedPath;
            } catch (_) {}
            isRecording = false;
            recordingClock.stop();
            recordingTicker?.cancel();
            recordingTicker = null;
          }
          final confirmed = await confirmDiscardTake('戻る');
          if (!confirmed) return;
          seekPreviewTimer?.cancel();
          await controller.stopPreviewPlayback();
          await removeTake();
          allowRecordingDialogPop = true;
          if (ctx.mounted) Navigator.pop(ctx, false);
        },
        child: StatefulBuilder(
          builder: (sCtx, setLocal) {
            final maxSec = max<double>(0.1, durationMs / 1000.0);
            return AlertDialog(
              backgroundColor: const Color(0xFF151522),
              title: Text(_tx('マイボイスを録音')),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: titleCtrl,
                        enabled: !isRecording && !isBusy,
                        decoration: InputDecoration(labelText: _tx('ボタン名')),
                      ),
                      if (recordedPath != null && durationMs > 0) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.play_arrow),
                          label: Text(_tx('範囲内再生（開始位置〜終了位置）')),
                          onPressed: isRecording || isBusy ? null : () async {
                            seekPreviewTimer?.cancel();
                            await controller.previewAudio(
                              filePath: recordedPath!, isAsset: false,
                              seekMs: (startSec * 1000).round(),
                              volume: 1.0,
                              durationMs: max<int>(100, ((endSec - startSec) * 1000).round()),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        _AlignedRangeBar(
                          labelText: _tx('再生区間'),
                          startValue: startSec,
                          endValue: endSec,
                          minBound: 0,
                          maxBound: maxSec,
                          minGap: min<double>(0.1, maxSec),
                          waveformLoader: () => controller.loadWaveformBars(
                            filePath: recordedPath!,
                            isAsset: false,
                            barCount: 64,
                          ),
                          summaryBuilder: (a, b) =>
                              '開始位置: ${a.toStringAsFixed(1)}秒 〜 終了位置: ${b.toStringAsFixed(1)}秒',
                          onChanged: (a, b, thumb) {
                            setLocal(() {
                              startSec = a;
                              endSec = b;
                              playheadSec = thumb == 'start' ? a : b;
                            });
                            final previewFrom = thumb == 'start' ? a : max<double>(a, b - 2.0);
                            scheduleVoicePreview(previewFrom, b);
                          },
                        ),
                      ],
                      if (recordedPath != null && durationMs > 0) ...[
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.graphic_eq),
                          label: Text(_tx(processedPath == null ? '音声加工を開く' : '音声加工を再調整')),
                          onPressed: isRecording || isBusy ? null : () async {
                            final result = await _showVoiceProcessingDialog(recordedPath!, initialProcessedPath: processedPath, previewStartMs: (startSec * 1000).round(), previewEndMs: (endSec * 1000).round());
                            if (result != null && mounted) {
                              final previous = processedPath;
                              setLocal(() => processedPath = result);
                              if (previous != null && previous != result) {
                                try { await File(previous).delete(); } catch (_) {}
                                try { await File('$previous.settings.json').delete(); } catch (_) {}
                              }
                            }
                          },
                        ),
                        if (processedPath != null)
                          Text(_tx('加工音を保存できます。元音声も別に保持されます。'), style: TextStyle(fontSize: 12, color: Colors.cyanAccent)),
                      ],
                      const SizedBox(height: 24),
                      Center(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: isRecording ? Colors.orangeAccent : const Color(0xFFFF2A85),
                            foregroundColor: isRecording ? Colors.black : Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 16),
                            minimumSize: const Size(190, 58),
                          ),
                          onPressed: isBusy
                              ? null
                              : () async {
                                  if (isRecording) {
                                    await stopTake(setLocal);
                                  } else {
                                    await startTake(setLocal);
                                  }
                                },
                          icon: Icon(isRecording ? Icons.stop_circle : Icons.mic, size: 22),
                          label: Text(
                            isRecording ? '録音を停止' : (recordedPath == null ? '録音開始' : '録り直す'),
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      if (isRecording)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text('${_tx('録音中')}  ${recordingClock.elapsed.inMinutes.toString().padLeft(2, '0')}:${(recordingClock.elapsed.inSeconds % 60).toString().padLeft(2, '0')}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              actionsAlignment: MainAxisAlignment.spaceBetween,
              actions: [
                TextButton(
                  onPressed: isBusy
                      ? null
                      : () async {
                          if (isRecording) {
                            final stoppedPath = await recorder.stop();
                            recordedPath = stoppedPath ?? recordedPath;
                            isRecording = false;
                            recordingClock.stop();
                            recordingTicker?.cancel();
                            recordingTicker = null;
                          }
                          if (isRecording) {
                            _showBriefToast(_tx('先に録音を停止してください。'), seconds: 2);
                            return;
                          }
                          final confirmed = await confirmDiscardTake('キャンセル');
                          if (!confirmed) return;
                          seekPreviewTimer?.cancel();
                          await controller.stopPreviewPlayback();
                          await removeTake();
                          allowRecordingDialogPop = true;
                          if (ctx.mounted) Navigator.pop(ctx, false);
                        },
                  child: Text(_tx('キャンセル')),
                ),
                FilledButton(
                  onPressed: isRecording || isBusy || recordedPath == null || durationMs <= 0
                      ? null
                      : () async {
                          seekPreviewTimer?.cancel();
                          await controller.stopPreviewPlayback();
                          final path = recordedPath!;
                          final safeStart = (startSec * 1000).round().clamp(0, durationMs).toInt();
                          final safeEnd = (endSec * 1000).round().clamp(safeStart + 1, durationMs).toInt();
                          await controller.placeButtonInCurrentLabel(
                            candidate: PickedAudioCandidate(
                              filePath: path,
                              isAsset: false,
                              title: titleCtrl.text.trim().isEmpty ? 'マイボイス' : titleCtrl.text.trim(),
                              durationMs: durationMs,
                            ),
                            title: titleCtrl.text.trim().isEmpty ? 'マイボイス' : titleCtrl.text.trim(),
                            dopagakiRandom: false,
                            rangeStartMs: safeStart,
                            rangeEndMs: safeEnd,
                            volume: 1.0,
                            djPlayType: DjButtonPlayType.timed,
                            djTouchDurationMs: max<int>(100, safeEnd - safeStart),
                            processedFilePath: processedPath,
                            useProcessedAudio: processedPath != null,
                          );
                          recordedPath = null;
                          allowRecordingDialogPop = true;
                          if (ctx.mounted) Navigator.pop(ctx, true);
                        },
                  child: Text(_tx('保存')),
                ),
              ],
            );
          },
        ),
      ),
    );

    seekPreviewTimer?.cancel();
    recordingTicker?.cancel();
    recordingClock.stop();
    await controller.stopPreviewPlayback();
    if (isRecording) {
      try { await recorder.stop(); } catch (_) {}
    }
    await recorder.dispose();
    if (saved != true) await removeTake();
    titleCtrl.dispose();
  }

  Future<String?> _showVoiceProcessingDialog(
    String originalPath, {
    String? initialProcessedPath,
    int previewStartMs = 0,
    int? previewEndMs,
  }) async {
    const defaults = <String, double>{
      'pitch': 0, 'brightness': 0, 'resonance': 0, 'bass': 0, 'echo': 0,
      'robot': 0, 'robotMix': 0, 'distortion': 0, 'tremolo': 0, 'radio': 0,
      'chorus': 0, 'reverb': 0, 'megaphone': 0, 'bitcrush': 0,
    };
    final settings = Map<String, double>.from(defaults);
    if (initialProcessedPath != null) {
      try {
        final sidecar = File('$initialProcessedPath.settings.json');
        if (await sidecar.exists()) {
          final saved = jsonDecode(await sidecar.readAsString()) as Map<String, dynamic>;
          for (final key in settings.keys) {
            final value = saved[key];
            if (value is num) settings[key] = value.toDouble();
          }
          // Backward compatibility with the former combined formant/radio controls.
          if (saved['formant'] is num) {
            settings['brightness'] = (saved['formant'] as num).toDouble();
            settings['resonance'] = (saved['formant'] as num).toDouble() * 0.5;
          }
          if (saved['vibrato'] is num) settings['tremolo'] = (saved['vibrato'] as num).toDouble();
          if (saved['bitcrush'] == null && saved['radio'] is num) {
            settings['bitcrush'] = (saved['radio'] as num).toDouble();
          }
        }
      } catch (_) {}
    }
    final player = AudioPlayer();
    String? outputPath;
    bool working = false;
    bool settingsChanged = true;
    int selectedTab = 0;
    String? selectedPreset;
    String? savedPresetName;
    final List<Map<String, dynamic>> savedVoicePresets = <Map<String, dynamic>>[];
    int? selectedSavedPresetIndex;
    final dir = await getApplicationDocumentsDirectory();
    final outDir = Directory('${dir.path}/my_voice');
    if (!await outDir.exists()) await outDir.create(recursive: true);
    final target = '${outDir.path}/processed_${DateTime.now().millisecondsSinceEpoch}.wav';
    final clipStart = Duration(milliseconds: max(0, previewStartMs));
    final clipEnd = previewEndMs == null || previewEndMs <= previewStartMs
        ? null
        : Duration(milliseconds: previewEndMs);
    Future<void> setPreviewSource(String path) async {
      final source = AudioSource.file(path);
      final clipped = clipEnd == null
          ? source
          : ClippingAudioSource(child: source, start: clipStart, end: clipEnd);
      await player.setAudioSource(clipped);
    }
    final userPresetFile = File('${outDir.path}/voice_preset_2.json');
    try {
      if (await userPresetFile.exists()) {
        final data = jsonDecode(await userPresetFile.readAsString()) as Map<String, dynamic>;
        final rawPresets = data['presets'];
        if (rawPresets is List) {
          for (final item in rawPresets) {
            if (item is Map) savedVoicePresets.add(Map<String, dynamic>.from(item));
          }
        } else if (data['settings'] is Map) {
          // 旧形式（1件保存）を新しい複数プリセット形式へ移行。
          savedVoicePresets.add({'id': 'legacy', 'name': data['name'] ?? 'マイプリセット', 'settings': data['settings']});
        }
        if (savedVoicePresets.isNotEmpty) {
          savedPresetName = savedVoicePresets.first['name'] as String?;
          selectedSavedPresetIndex = 0;
        }
      }
    } catch (_) {}

    Future<void> persistVoicePresets() async {
      await userPresetFile.writeAsString(jsonEncode({'presets': savedVoicePresets}));
    }

    Future<void> saveVoicePreset(StateSetter setLocal) async {
      if (savedVoicePresets.length >= 12) {
        _showBriefToast(_tx('簡易2に保存できるプリセットは最大12個です。'), seconds: 2);
        return;
      }
      final nameCtrl = TextEditingController(text: 'マイプリセット${savedVoicePresets.length + 1}');
      final name = await showDialog<String>(context: context, builder: (nameCtx) => AlertDialog(
        title: Text(_tx('簡易2に保存')),
        content: TextField(controller: nameCtrl, autofocus: true, maxLength: 24, decoration: InputDecoration(labelText: _tx('プリセット名'))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(nameCtx), child: Text(_tx('キャンセル'))),
          FilledButton(onPressed: () => Navigator.pop(nameCtx, nameCtrl.text.trim()), child: Text(_tx('保存'))),
        ],
      ));
      final cleanName = name?.trim() ?? '';
      nameCtrl.dispose();
      if (cleanName.isEmpty) return;
      savedVoicePresets.add({'id': DateTime.now().microsecondsSinceEpoch.toString(), 'name': cleanName, 'settings': Map<String, double>.from(settings)});
      await persistVoicePresets();
      setLocal(() {
        selectedSavedPresetIndex = savedVoicePresets.length - 1;
        savedPresetName = cleanName;
        selectedPreset = '簡易2';
      });
      _showBriefToast(_tx('簡易2に保存しました。'));
    }

    Future<bool> makeProcessed(StateSetter setLocal) async {
      if (working) return false;
      setLocal(() => working = true);
      try {
        await player.stop();
        await VoiceEffects.process(inputPath: originalPath, outputPath: target, settings: settings);
        await File('$target.settings.json').writeAsString(jsonEncode(settings));
        outputPath = target;
        settingsChanged = false;
        await setPreviewSource(target);
        setLocal(() => working = false);
        return true;
      } catch (e) {
        setLocal(() => working = false);
        _showBriefToast(_tx('加工に失敗しました: $e'), seconds: 3);
        return false;
      }
    }

    final presets = <String, Map<String, double>>{
      // Original four presets retained and migrated to all fourteen controls.
      '子供': {'pitch': 7, 'brightness': .48, 'resonance': .35, 'bass': .05},
      '幽霊': {'pitch': 2, 'brightness': -.30, 'resonance': -.25, 'echo': .65, 'robot': .15, 'tremolo': .20, 'reverb': .35},
      'ロボット': {'robot': .90, 'robotMix': .85, 'distortion': .20, 'bitcrush': .12},
      'ラジオ': {'radio': .90, 'bitcrush': .15, 'megaphone': .10},
      '女性': {'pitch': 3.5, 'brightness': .32, 'resonance': .24, 'bass': .08, 'chorus': .12, 'reverb': .08},
      '男性': {'pitch': -2, 'brightness': -.08, 'resonance': .12, 'bass': .38, 'reverb': .05},
      '老人': {'pitch': -3, 'brightness': -.18, 'resonance': -.12, 'bass': .18, 'tremolo': .22, 'reverb': .12},
      'アニメ': {'pitch': 5.5, 'brightness': .62, 'resonance': .42, 'bass': .04, 'chorus': .24},
      'モンスター': {'pitch': -5, 'brightness': -.42, 'resonance': -.36, 'bass': .62, 'distortion': .24, 'reverb': .28},
    };
    for (final preset in presets.values) {
      for (final key in defaults.keys) { preset.putIfAbsent(key, () => 0); }
    }

    final groups = <List<(String, String, double, double, bool)>>[
      [
        ('pitch', '声の高さ', -12, 12, true),
        ('brightness', '声の明るさ・硬さ', -1, 1, false),
        ('resonance', '声道・響きの輪郭', -1, 1, false),
        ('bass', '低音の厚み', 0, 1, false),
        ('echo', 'エコー', 0, 1, false),
      ],
      [
        ('robot', 'ロボット変調の深さ', 0, 1, false),
        ('robotMix', 'ロボット原音ミックス', 0, 1, false),
        ('distortion', '歪み', 0, 1, false),
        ('tremolo', 'トレモロ', 0, 1, false),
        ('radio', 'ラジオ帯域', 0, 1, false),
      ],
      [
        ('chorus', 'コーラス', 0, 1, false),
        ('reverb', 'リバーブ', 0, 1, false),
        ('megaphone', '電話・メガホン', 0, 1, false),
        ('bitcrush', 'ビットクラッシュ', 0, 1, false),
      ],
    ];

    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setLocal) {
        Widget effectGroup(int groupIndex) => Column(children: groups[groupIndex].map((item) {
          final key = item.$1;
          final value = settings[key] ?? 0;
          final isPitch = item.$5;
          final minV = item.$3;
          final maxV = item.$4;
          final display = isPitch ? '${value.toStringAsFixed(1)} st' : '${(value * 100).round()}%';
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(_tx(item.$2), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                Text(display, style: const TextStyle(fontSize: 12, color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
              ]),
              Slider(
                value: value.clamp(minV, maxV).toDouble(), min: minV, max: maxV,
                divisions: isPitch ? 48 : 100,
                label: display,
                onChanged: working ? null : (next) => setLocal(() {
                  settings[key] = next;
                  settingsChanged = true;
                  selectedPreset = null;
                }),
              ),
              if (minV < 0) Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(_tx('低い / 暗い'), style: TextStyle(fontSize: 9, color: Colors.white54)),
                Text(_tx('0'), style: TextStyle(fontSize: 9, color: Colors.white54)),
                Text(_tx('高い / 明るい'), style: TextStyle(fontSize: 9, color: Colors.white54)),
              ]),
            ]),
          );
        }).toList());

        Widget verticalTab(int index, String label) {
          final selected = selectedTab == index;
          return Expanded(child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: working ? null : () => setLocal(() => selectedTab = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 130),
                constraints: const BoxConstraints(minHeight: 54),
                padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
                decoration: BoxDecoration(
                  color: selected ? const Color(0xFF00AFC4) : const Color(0xFF29293A),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: selected ? Colors.cyanAccent : Colors.white24, width: selected ? 2 : 1),
                ),
                child: Center(child: Text(controller.appLanguage == AppLanguage.ja || controller.appLanguage == AppLanguage.zhHans || controller.appLanguage == AppLanguage.zhHant ? label.split('').join('\n') : label, textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10, height: 1.05, fontWeight: FontWeight.bold,
                    color: selected ? Colors.black : Colors.white))),
              ),
            ),
          ));
        }

        return AlertDialog(
          backgroundColor: const Color(0xFF151522),
          title: Text(_tx('音声加工')),
          content: SizedBox(
            width: 440,
            height: 440,
            child: Column(
              children: [
                Row(children: [
                  verticalTab(0, _tx('基本')), verticalTab(1, _tx('特殊')), verticalTab(2, _tx('特殊2')),
                  verticalTab(3, _tx('簡易')), verticalTab(4, _tx('簡易2')),
                ]),
                const SizedBox(height: 8),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      if (selectedTab == 0) effectGroup(0),
                      if (selectedTab == 1) effectGroup(1),
                      if (selectedTab == 2) effectGroup(2),
                      if (selectedTab == 3) Wrap(spacing: 7, runSpacing: 7, children: presets.entries.map((entry) {
                        final selected = selectedPreset == entry.key;
                        return ChoiceChip(
                          label: Text(_tx(entry.key)), selected: selected,
                          selectedColor: Colors.cyanAccent,
                          backgroundColor: const Color(0xFF29293A),
                          labelStyle: TextStyle(color: selected ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
                          side: BorderSide(color: selected ? Colors.white : Colors.white24, width: selected ? 2 : 1),
                          onSelected: working ? null : (_) => setLocal(() {
                            settings..clear()..addAll(entry.value);
                            selectedPreset = entry.key;
                            settingsChanged = true;
                          }),
                        );
                      }).toList()),
                      if (selectedTab == 4) Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Row(children: [
                          Expanded(child: Text('${_tx('簡易2')}：${savedVoicePresets.length}/12', style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold))),
                          FilledButton.tonalIcon(
                            onPressed: working || savedVoicePresets.length >= 12 ? null : () => saveVoicePreset(setLocal),
                            icon: const Icon(Icons.add, size: 17), label: Text(_tx('新規保存')),
                          ),
                        ]),
                        const SizedBox(height: 8),
                        if (savedVoicePresets.isEmpty)
                          Padding(padding: const EdgeInsets.all(12), child: Text(_tx('保存したプリセットはありません。'), style: const TextStyle(color: Colors.white60)))
                        else
                          ...savedVoicePresets.asMap().entries.map((slot) {
                            final index = slot.key;
                            final preset = slot.value;
                            final isSelected = selectedSavedPresetIndex == index;
                            final presetName = preset['name']?.toString() ?? 'プリセット${index + 1}';
                            return Card(
                              color: isSelected ? const Color(0xFF17333B) : const Color(0xFF242433),
                              margin: const EdgeInsets.only(bottom: 6),
                              child: ListTile(
                                dense: true,
                                title: Text(presetName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                                leading: Text('${index + 1}', style: const TextStyle(color: Colors.cyanAccent)),
                                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                                  IconButton(
                                    tooltip: _tx('呼び出す'), icon: const Icon(Icons.download, color: Colors.cyanAccent, size: 20),
                                    onPressed: working ? null : () {
                                      final values = Map<String, dynamic>.from(preset['settings'] as Map? ?? {});
                                      setLocal(() {
                                        for (final key in defaults.keys) { final v = values[key]; settings[key] = v is num ? v.toDouble() : 0; }
                                        selectedSavedPresetIndex = index; savedPresetName = presetName; selectedPreset = '簡易2'; settingsChanged = true;
                                      });
                                    },
                                  ),
                                  IconButton(
                                    tooltip: _tx('削除'), icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                    onPressed: working ? null : () async {
                                      final yes = await showDialog<bool>(context: ctx, builder: (dCtx) => AlertDialog(
                                        title: Text(_tx('削除確認')), content: Text(_tx('「$presetName」を削除しますか？')),
                                        actions: [TextButton(onPressed: () => Navigator.pop(dCtx, false), child: Text(_tx('キャンセル'))), FilledButton(onPressed: () => Navigator.pop(dCtx, true), child: Text(_tx('削除')))],
                                      ));
                                      if (yes != true) return;
                                      savedVoicePresets.removeAt(index);
                                      await persistVoicePresets();
                                      setLocal(() { selectedSavedPresetIndex = null; savedPresetName = null; });
                                    },
                                  ),
                                ]),
                                onTap: () => setLocal(() { selectedSavedPresetIndex = index; savedPresetName = presetName; }),
                              ),
                            );
                          }),
                      ]),
                    ]),
                  ),
                ),
                const Divider(height: 12),
                Row(children: [
                  Expanded(child: OutlinedButton.icon(
                    onPressed: working ? null : () async {
                      try {
                        await player.stop();
                        await setPreviewSource(originalPath);
                        await player.play();
                      } catch (e) { _showBriefToast(_tx('原音を再生できませんでした: $e'), seconds: 3); }
                    }, icon: const Icon(Icons.hearing), label: Text(_tx('原音を視聴')))),
                  const SizedBox(width: 7),
                  Expanded(child: OutlinedButton.icon(
                    onPressed: working ? null : () async {
                      final ok = await makeProcessed(setLocal);
                      if (ok) unawaited(player.play().catchError((e) => _showBriefToast(_tx('加工音を再生できませんでした: $e'), seconds: 3)));
                    }, icon: const Icon(Icons.graphic_eq), label: Text(_tx(working ? '加工中…' : '加工音を視聴')))),
                ]),
                if (outputPath != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(
                  _tx(settingsChanged ? '設定変更あり：適用時に再加工します。' : '現在の加工音を試聴できます。'),
                  style: const TextStyle(color: Colors.cyanAccent, fontSize: 11))),
              ],
            ),
          ),
          actions: [
            SizedBox(width: double.infinity, child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(width: double.infinity, child: FilledButton(
                onPressed: working ? null : () async {
                  final ok = outputPath != null && !settingsChanged ? true : await makeProcessed(setLocal);
                  if (ok && ctx.mounted) Navigator.pop(ctx, outputPath);
                }, child: Text(_tx('この加工音を使う')))),
              Row(children: [
                const SizedBox(width: 8),
                Expanded(child: TextButton(
                  onPressed: working ? null : () => Navigator.pop(ctx),
                  child: Text(_tx('キャンセル')))),
              ]),
            ])),
          ],
        );
      }),
    );
    await player.dispose();
    if (result == null && outputPath != null) {
      try { await File(outputPath!).delete(); } catch (_) {}
      try { await File('$outputPath.settings.json').delete(); } catch (_) {}
    }
    return result;
  }

  Future<void> _onPlaceButtonPressed() async {
    if (controller.currentMode == PlayMode.myVoice) {
      await _showMyVoiceRecordingDialog();
      return;
    }
    if (controller.isSelectionDeleteMode) {
      _showBriefToast(_tx('選択削除中です。'), seconds: 2);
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

    if (controller.hasAnyOwnedCostume || controller.myVoiceCostumeItems.isNotEmpty) {
      final modeChoice = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: const Color(0xFF151522),
            title: Text(_tx('ボタン登録方法を選択'),
              textAlign: TextAlign.center,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(_tx('端末の音源、購入済みの着せ替え、またはマイボイスのボタンを選んでください。'),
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
                    child: Text(_tx('端末から選ぶ'),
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
                    child: Text(_tx('着せ替えから選ぶ'),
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
                    child: Text(_tx('キャンセル'),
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

    final isDj = controller.currentMode == PlayMode.dj ||
        controller.currentMode == PlayMode.myVoice;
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
        initialDjPlayType: DjButtonPlayType.timed,
        onSave: (vol, djPlayType) async {
          await controller.placeButtonInCurrentLabel(
            candidate: candidate!,
            title: costume!.title,
            dopagakiRandom: false,
            rangeStartMs: startMs,
            rangeEndMs: endMs,
            volume: vol,
            djPlayType: isDj ? djPlayType : DjButtonPlayType.hold,
            djTouchDurationMs: max<int>(100, endMs - startMs),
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
      initialDjPlayType: DjButtonPlayType.timed,
      initialDjTouchDurationMs: max<int>(100, fileDurationMs),
      onSave: (
        title,
        dopagakiRandom,
        savedStartMs,
        savedEndMs,
        volume,
        djPlayType,
        djTouchDurationMs,
        processedFilePath,
        useProcessedAudio,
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
          processedFilePath: processedFilePath,
          useProcessedAudio: useProcessedAudio,
        );
      },
    );
  }

  Future<void> _openButtonSettings(SoundButtonModel btn) async {
    if (controller.isSelectionDeleteMode) {
      _showBriefToast(_tx('選択削除中です。'), seconds: 2);
      return;
    }
    final isDj = controller.currentMode == PlayMode.dj ||
        controller.currentMode == PlayMode.myVoice;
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
      filePath: btn.playbackFilePath,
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
      initialProcessedFilePath: btn.processedFilePath,
      initialUseProcessedAudio: btn.useProcessedAudio,
      deleteWarning: controller.currentMode == PlayMode.myVoice
          ? controller.myVoiceDeletionWarning(btn.id)
          : null,
      onVoiceProcess: (controller.currentMode != PlayMode.myVoice || btn.isAsset) ? null : () => _showVoiceProcessingDialog(btn.filePath, initialProcessedPath: btn.processedFilePath, previewStartMs: btn.rangeStartMs, previewEndMs: btn.rangeEndMs),
      onSave: (
        title,
        dopagakiRandom,
        savedStartMs,
        savedEndMs,
        volume,
        djPlayType,
        djTouchDurationMs,
        processedFilePath,
        useProcessedAudio,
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
          useProcessedAudio: useProcessedAudio,
          updateProcessedFile: true,
          processedFilePath: processedFilePath,
        );
        if (btn.processedFilePath != null && btn.processedFilePath != processedFilePath) {
          try { await File(btn.processedFilePath!).delete(); } catch (_) {}
          try { await File('${btn.processedFilePath}.settings.json').delete(); } catch (_) {}
        }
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
    String? initialProcessedFilePath,
    bool initialUseProcessedAudio = false,
    Future<String?> Function()? onVoiceProcess,
    required Future<void> Function(
      String title,
      bool dopagakiRandom,
      int rangeStartMs,
      int? rangeEndMs,
      double volume,
      DjButtonPlayType djPlayType,
      int djTouchDurationMs,
      String? processedFilePath,
      bool useProcessedAudio,
    ) onSave,
    Future<void> Function()? onDelete,
    String? deleteWarning,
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
    String? processedFilePath = initialProcessedFilePath;
    bool useProcessedAudio = initialUseProcessedAudio && initialProcessedFilePath != null;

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
                      decoration: InputDecoration(labelText: _tx('ボタン名')),
                    ),
                    if (onVoiceProcess != null) ...[
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(child: OutlinedButton.icon(
                          onPressed: () async {
                            final path = await onVoiceProcess!();
                            if (path != null && ctx.mounted) setLocal(() { processedFilePath = path; useProcessedAudio = true; });
                          },
                          icon: const Icon(Icons.graphic_eq),
                          label: Text(_tx(processedFilePath == null ? '音声加工' : '音声加工を再調整')),
                        )),
                        const SizedBox(width: 8),
                        Column(mainAxisSize: MainAxisSize.min, children: [
                          Text(_tx('再生音声')),
                          Switch(value: useProcessedAudio, onChanged: processedFilePath == null ? null : (v) => setLocal(() => useProcessedAudio = v)),
                          Text(_tx(useProcessedAudio ? '加工後' : '元の声'), style: const TextStyle(fontSize: 11)),
                        ]),
                      ]),
                      Text(_tx(processedFilePath == null ? '元音声で再生' : (useProcessedAudio ? '加工音で再生' : '元音声で再生')), style: const TextStyle(fontSize: 12, color: Colors.cyanAccent)),
                    ],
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
                          title: Text(_tx('指定時間再生')),
                          subtitle: Text(
                            isTimedPlay
                                ? 'ON：設定時間だけ再生'
                                : 'OFF：押している間だけ再生',
                          ),
                          value: isTimedPlay,
                          onChanged: (v) {
                            setLocal(() => isTimedPlay = v);
                          },
                        ),
                      ),
                      if (isTimedPlay) ...[
                        const SizedBox(height: 8),
                        Text(_tx('再生時間：${djTouchSec.toStringAsFixed(1)}秒 / 最大 ${timedMaxSec.toStringAsFixed(1)}秒'),
                          style: const TextStyle(fontSize: 12),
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
                        child: Text(_tx('着せ替え固定区間: 開始 ${startSec.toStringAsFixed(1)}秒 〜 終了 ${endSec.toStringAsFixed(1)}秒（変更不可）'),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF00F0FF),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    else
                      _AlignedRangeBar(
                        labelText: _tx('再生区間（ファイル尺: ${safeMaxSec.toStringAsFixed(1)}秒）'),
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
                            final oldMax = max<double>(0.1, endSec - startSec);
                            final wasAtMaximum = (djTouchSec - oldMax).abs() < 0.11;
                            startSec = s;
                            endSec = e;
                            final nextMax = max<double>(0.1, e - s);
                            if (wasAtMaximum || djTouchSec > nextMax) {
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
                          title: Text(_tx('ドパガキ機能（ランダム再生）')),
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
                    Text(_tx('音量: ${(volume * 100).round()}%')),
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
                                  title: Text(_tx('ボタンの削除')),
                                  content: Text(_tx([
                                    '「${titleCtrl.text}」を削除しますか？',
                                    if (deleteWarning != null && deleteWarning.isNotEmpty) deleteWarning,
                                  ].join('\n\n'))),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(cCtx, false),
                                      child: Text(_tx('キャンセル')),
                                    ),
                                    FilledButton(
                                      style: FilledButton.styleFrom(
                                        backgroundColor: Colors.redAccent,
                                      ),
                                      onPressed: () =>
                                          Navigator.pop(cCtx, true),
                                      child: Text(_tx('削除する')),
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
                          label: Text(_tx('このボタンを削除')),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, 'cancel'),
                  child: Text(_tx('キャンセル')),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, 'save'),
                  child: Text(_tx('保存')),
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
        processedFilePath,
        useProcessedAudio,
      );
    }
  }

  Future<void> _showColumnPickerDialog() async {
    if (controller.isSelectionDeleteMode) {
      _showBriefToast(_tx('選択削除中です。'), seconds: 2);
      return;
    }
    final selected = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: const Color(0xFF151522),
        title: Text(_tx('列数を選択')),
        children: [2, 3, 4]
            .map(
              (c) => SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, c),
                child: Row(
                  children: [
                    Text(_tx('$c列'), style: const TextStyle(fontSize: 15)),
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
          title: Text(_tx('選択削除の確認')),
          content: Text(_tx([
              '選択した $count 件を削除しますか？',
              if (controller.selectedDeleteIncludesMyVoicePlacements)
                '選択したマイボイスのうち他モードにも配置されているボタンは、他モード側の配置も削除されます。',
            ].join('\n\n'))),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(_tx('いいえ')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(_tx('はい')),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      await controller.executeSelectionDelete();
      _showBriefToast(_tx('$count件削除しました'), seconds: 2);
    } else {
      controller.cancelSelectionDeleteMode();
    }
  }

  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final topHeight = controller.isFullScreen
        ? 36.0
        : max<double>(136.0, screenHeight * 0.16).toDouble();
    final bgAssetPath = controller.activeBackgroundAssetPath;

    return AnimatedBuilder(
      animation: Listenable.merge([_shakeController, _glitchController, _kpSpendCottonController]),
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
                controller.currentMode == PlayMode.concert
                    ? _buildConcertMediaImage(bgAssetPath, fit: BoxFit.cover)
                    : Image.asset(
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
                if (_kpSpendCottonCount > 0)
                  IgnorePointer(child: CustomPaint(
                    painter: _KpCottonSpendPainter(count: _kpSpendCottonCount, startBalance: _kpSpendCottonStartBalance, colorIndex: _kpSpendCottonColorIndex, progress: _kpSpendCottonController.value),
                    child: const SizedBox.expand(),
                  )),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildKpHeaderEntry({required bool compact}) {
    return InkWell(
      onTap: _openKpScreen,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: compact ? 4 : 5, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${_kpWallet.balance} KP', style: const TextStyle(fontSize: 10, color: Color(0xFFFFD66B), fontWeight: FontWeight.bold)),
            Text('KPを貯める', style: TextStyle(fontSize: compact ? 8 : 9, color: const Color(0xFF00F0FF))),
          ],
        ),
      ),
    );
  }

  Future<void> _addKpCreatureTab() async {
    if (!_kpWallet.canAddCreature) return;
    final nameController = TextEditingController(text: 'ケサラン${_kpWallet.tabCount + 1}');
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('新しいケサランパサラン'),
        content: TextField(controller: nameController, autofocus: true, maxLength: 20, decoration: const InputDecoration(labelText: '名前')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('キャンセル')),
          FilledButton(onPressed: () => Navigator.pop(ctx, nameController.text), child: const Text('追加')),
        ],
      ),
    );
    nameController.dispose();
    if (name == null || !mounted || name.trim().isEmpty) return;
    final addedIndex = _kpWallet.addCreature(name);
    if (addedIndex >= 0) {
      setState(() => _kpSelectedTabForHeader = addedIndex);
      _kpWallet.selectTab(addedIndex);
    }
  }

  Future<void> _renameKpCreatureTab(int index) async {
    if (index < 0 || index >= _kpWallet.tabCount) return;
    final nameController = TextEditingController(text: _kpWallet.creatures[index].name);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ケサランパサランの名前'),
        content: TextField(controller: nameController, autofocus: true, maxLength: 20, decoration: const InputDecoration(labelText: '名前')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('キャンセル')),
          FilledButton(onPressed: () => Navigator.pop(ctx, nameController.text), child: const Text('保存')),
        ],
      ),
    );
    nameController.dispose();
    if (name != null && mounted && name.trim().isNotEmpty) await _kpWallet.renameCreature(index, name);
  }

  Widget _buildKpTabsRow() {
    final canAdd = _kpWallet.canAddCreature;
    return SizedBox(
      height: 24,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _kpWallet.tabCount + (canAdd ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          if (index >= _kpWallet.tabCount) {
            return GestureDetector(
              onTap: _addKpCreatureTab,
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: const Color(0x2239D6A5), borderRadius: BorderRadius.circular(5), border: Border.all(color: const Color(0x8878E5B5))),
                child: const Icon(Icons.add, size: 15, color: Color(0xFF78E5B5)),
              ),
            );
          }
          final selected = _kpSelectedTabForHeader == index;
          return GestureDetector(
            onTap: () {
              setState(() => _kpSelectedTabForHeader = index);
              _kpWallet.selectTab(index);
            },
            onLongPress: () => _renameKpCreatureTab(index),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF00F0FF).withOpacity(.18) : Colors.transparent,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(_kpWallet.creatures[index].name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10.5, color: selected ? const Color(0xFF00F0FF) : Colors.white70, fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
            ),
          );
        },
      ),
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
            Expanded(
              child: Text(_tx('ドパガキミュージアム'),
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
            _buildKpHeaderEntry(compact: true),
            GestureDetector(
              onLongPress: () => _showControlDescriptionDialog(
                title: '着せ替え SHOP',
                description:
                    'タップすると着せ替えSHOPが開きます。専用グラフィックと音声がセットになった猫ボタンなどを試聴（1日3回まで）・入手できます。',
              ),
              child: InkWell(
                onTap: _showCostumeShopDialog,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Text(_tx('SHOP'),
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
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.fullscreen_exit,
                      size: 18,
                      color: Color(0xFF00F0FF),
                    ),
                    SizedBox(width: 4),
                    Text(_tx('全画面解除'),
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
                Expanded(
                  child: Text(_tx('ドパガキミュージアム'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800),
                  ),
                ),
                _buildKpHeaderEntry(compact: false),
                GestureDetector(
                  onLongPress: () => _showControlDescriptionDialog(
                    title: '着せ替え SHOP',
                    description:
                        'タップすると着せ替えSHOPが開きます。専用グラフィックと音声がセットになった猫ボタンなどを試聴（1日3回まで）・入手できます。',
                  ),
                  child: InkWell(
                    onTap: _showCostumeShopDialog,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Text(_tx('SHOP'),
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
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.fullscreen,
                          size: 17,
                          color: Color(0xFF00F0FF),
                        ),
                        SizedBox(width: 2),
                        Text(_tx('全画面'),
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
                    if (_showKpScreen) setState(() => _showKpScreen = false);
                    if (mode == PlayMode.concert) {
                      await controller.setPlayMode(PlayMode.concert);
                      unawaited(controller.refreshRemoteConcertList());
                      return;
                    }
                    await controller.setPlayMode(mode);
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
          if (_showKpScreen)
            _buildKpTabsRow()
          else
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
                      final baseTabName =
                          MuseumController.formatTabDisplayName(tab.name);
                      String displayName = baseTabName;
                      if (controller.currentMode == PlayMode.concert &&
                          tab.id != MuseumController.ticketBoothTabId) {
                        final pack = controller.concertPackById(tab.id);
                        if (pack != null && pack.sessionExpiresAtEpochMs != null) {
                          final nowMs = DateTime.now().millisecondsSinceEpoch;
                          final hm = pack.remainingSessionHmTextAt(nowMs);
                          displayName = '$baseTabName(残り$hm)';
                        }
                      }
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
                if (controller.currentMode != PlayMode.concert)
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
    if (_showKpScreen || controller.currentMode == PlayMode.concert) {
      return const SizedBox.shrink();
    }
    final isSelDel = controller.isSelectionDeleteMode;
    final selCount = controller.selectedDeleteCount;
    final isAutoTimer = controller.currentMode == PlayMode.autoTimer;

    Widget compactButton({
      required Color background,
      required Color foreground,
      required IconData icon,
      required String label,
      required VoidCallback onPressed,
      required VoidCallback onLongPress,
      Color? borderColor,
      double width = 54,
    }) {
      return SizedBox(
        width: width,
        height: 40,
        child: GestureDetector(
          onLongPress: onLongPress,
          child: OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              backgroundColor: background,
              foregroundColor: foreground,
              side: BorderSide(color: borderColor ?? background),
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14),
                const SizedBox(width: 3),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    softWrap: true,
                    overflow: TextOverflow.clip,
                    style: const TextStyle(fontSize: 9.5, height: 1.05, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
      color: const Color(0xFF0E0E17).withOpacity(0.82),
      child: Row(
        children: [
          compactButton(
            width: 43,
            background: const Color(0xFFD62839),
            foreground: Colors.white,
            icon: Icons.stop,
            label: '停\n止',
            onPressed: () => controller.stopAllPlayback(),
            onLongPress: () => _showControlDescriptionDialog(
              title: '停止ボタン',
              description: '現在再生中のすべての音声や自動タイマーの再生を即座に一括停止します。',
            ),
          ),
          const SizedBox(width: 3),
          compactButton(
            width: 53,
            background: const Color(0xFF00AFC0),
            foreground: Colors.white,
            icon: Icons.nights_stay_outlined,
            label: '背面\n再生',
            onPressed: () => unawaited(controller.sendAppToBackground()),
            onLongPress: () => _showControlDescriptionDialog(
              title: '背面再生ボタン',
              description: 'このボタンを押したときだけバックグラウンド待機状態になり、再生中の音声や自動タイマーを維持したまま画面を閉じることができます。復帰時は直前の画面に戻ります。',
            ),
          ),
          if (isAutoTimer) ...[
            const SizedBox(width: 3),
            Expanded(
              child: _buildAutoTimerBar(),
            ),
          ] else ...[
            const Spacer(),
          ],
          const SizedBox(width: 3),
          compactButton(
            width: 52,
            background: isSelDel ? Colors.amberAccent : const Color(0xFF2A2A42),
            foreground: isSelDel ? Colors.black : Colors.white,
            icon: Icons.delete_outline,
            label: isSelDel ? '$selCount件\n削除' : '選択\n削除',
            onPressed: _onSelectionDeleteButtonPressed,
            onLongPress: () => _showControlDescriptionDialog(
              title: '選択削除ボタン',
              description: 'タップすると選択削除モードに切り替わります。消したいボタンを複数タップしてチェックを入れ、もう一度押すとまとめて削除できます。',
            ),
          ),
          const SizedBox(width: 3),
          const SizedBox(width: 3),
          compactButton(
            width: 33,
            background: const Color(0xFF2A2A42),
            foreground: Colors.white,
            icon: Icons.view_column_outlined,
            label: '列',
            onPressed: _showColumnPickerDialog,
            onLongPress: () => _showControlDescriptionDialog(
              title: '列ボタン',
              description: '配置済み音声ボタンの列数を2列・3列・4列から選択します。',
            ),
          ),
        ],
      ),
    );
  }

  String _formatMegabytes(int bytes) =>
      '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';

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
            final packs = controller.concertPacks.values.toList();

            return AlertDialog(
              backgroundColor: const Color(0xFF151522),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Color(0xFF00F0FF), width: 1.3),
              ),
              title: Row(
                children: [
                  Icon(Icons.confirmation_number, color: Color(0xFFFF2A85)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(_tx('チケット売り場＆コンサート選択'),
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
                          Text(_tx('所持チケット: $tickets枚（コンサートは入場後1時間で期限が切れます）'),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF00F0FF),
                            ),
                          ),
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
                                      _showBriefToast(_tx('チケットを1枚入手しました（期限なし）'), seconds: 2);
                                    }
                                  },
                                );
                              },
                              icon: const Icon(Icons.ondemand_video, size: 17),
                              label: Text(_tx('広告を見てチケット入手（+1枚）'),
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(_tx('開催中コンサート一覧'),
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (packs.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Text(_tx('現在保存先にZIPがありません。'),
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
                                    Text(_tx('${pack.zipFileName} (${_formatBytes(pack.fileSizeBytes)})'),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Colors.white60,
                                      ),
                                    ),
                                    if (!pack.isCompleted && pack.downloadedBytes > 0)
                                      Text(_tx('途中経過: ${(pack.progressRatio * 100).round()}%（途中再開対応）'),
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
                  child: Text(_tx('閉じる')),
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
      _showBriefToast(_tx('保存先にZIPがないためコンサート終了として消去しました'), seconds: 2);
      return;
    }

    final requiredTickets = max<int>(1, pack.ticketCost);
    if (controller.validConcertTicketCount < requiredTickets) {
      _showBriefToast(_tx('チケットがありません。広告から入手してください'), seconds: 2);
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
            title: Text(_tx('コンサートデータのダウンロード確認'),
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_tx('ZIP名（コンサート名）: ${pack.zipFileName}（${pack.tabName}）'),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00F0FF),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(_tx('ファイル容量: ${_formatBytes(pack.fileSizeBytes)}'),
                    style: const TextStyle(fontSize: 12.5, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(_tx('このコンサートを楽しむにはデータのダウンロードが必要です。ダウンロードを開始しますか？'),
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
                    child: Text(
                      localizeUiText(controller.appLanguage, MuseumController.concertExpirationNotice),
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
                child: Text(_tx('キャンセル')),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFF2A85),
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(_tx('ダウンロード開始')),
              ),
            ],
          ),
        ),
      );
      if (confirmed != true || !mounted) return;

      final reserved = await controller.reserveConcertTickets(pack.zipFileName, requiredTickets);
      if (!reserved) {
        _showBriefToast(_tx('チケットが足りません（必要: $requiredTickets枚）'), seconds: 2);
        return;
      }
      final ok = await _downloadConcertWithProgress(pack.zipFileName);
      if (!ok) {
        await controller.refundReservedConcertTickets(pack.zipFileName);
        if (mounted) _showBriefToast(_tx('ダウンロードを中断しました。保存済みデータから再開できます。チケットは返却しました。'), seconds: 3);
        return;
      }
      await controller.commitConcertTickets(pack.zipFileName);
      await controller.activateConcertSession(pack.concertId, hours: 1);
    } else {
      final reserved = await controller.reserveConcertTickets(pack.zipFileName, requiredTickets);
      if (!reserved) {
        _showBriefToast(_tx('チケットが足りません（必要: $requiredTickets枚）'), seconds: 2);
        return;
      }
      await controller.commitConcertTickets(pack.zipFileName);
      await controller.activateConcertSession(pack.concertId, hours: 1);
    }

    await controller.selectConcertTab(pack.concertId);
    if (mounted) {
      _showBriefToast(_tx('${pack.tabName} に入場しました（チケット$requiredTickets枚消費）'), seconds: 2);
    }
  }

  Widget _buildConcertMediaImage(
    String? path, {
    BoxFit fit = BoxFit.contain,
  }) {
    if (path == null || path.isEmpty) return const SizedBox.shrink();
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: fit,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    }
    return Image.file(
      File(path),
      fit: fit,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
    );
  }

  Future<bool> _downloadConcertWithProgress(String zipFileName) async {
    // ダウンロード専用の前面ダイアログは表示せず、一覧行の進捗だけを更新する。
    return controller.downloadAndUnpackZipConcert(zipFileName);
  }

  Future<void> _retryConcertDownload(String zipFileName) async {
    final cost = MuseumController.parseTicketCostFromName(zipFileName);
    if (controller.validConcertTicketCount < cost) {
      _showBriefToast(_tx('チケットが足りません（必要: $cost枚）。広告から入手してください。'), seconds: 2);
      return;
    }
    final reserved = await controller.reserveConcertTickets(zipFileName, cost);
    if (!reserved) {
      _showBriefToast(_tx('チケットが足りません（必要: $cost枚）'), seconds: 2);
      return;
    }
    final ok = await _downloadConcertWithProgress(zipFileName);
    if (!ok) {
      await controller.refundReservedConcertTickets(zipFileName);
      if (mounted) _showBriefToast(_tx('ダウンロードを中断しました。保存済みデータから再開できます。チケットは返却しました。'), seconds: 3);
      return;
    }
    await controller.commitConcertTickets(zipFileName);
    final concertId = 'concert_${zipFileName.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_')}';
    await controller.activateConcertSession(concertId, hours: 1);
    if (mounted) _showBriefToast(_tx('${MuseumController.zipToConcertTitle(zipFileName)} に入場しました（1時間カウント開始）'), seconds: 2);
  }

  Future<void> _confirmAndDownloadConcertZip(String zipFileName) async {
    final title = MuseumController.zipToConcertTitle(zipFileName);
    final cost = MuseumController.parseTicketCostFromName(zipFileName);
    if (controller.validConcertTicketCount < cost) {
      _showBriefToast(_tx('チケットが足りません（必要: $cost枚）。広告から入手してください。'), seconds: 2);
      return;
    }
    final sizeBytes = await controller.fetchConcertZipSizeBytes(zipFileName);
    if (!mounted) return;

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
          title: Text(_tx('$title のダウンロード確認'),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          content: Text(localizeUiText(controller.appLanguage, '消費チケット: $cost枚\nDL容量: ${sizeBytes > 0 ? _formatBytes(sizeBytes) : "ダウンロード時に表示"}\n\n${MuseumController.concertExpirationNotice}'),
            style: const TextStyle(fontSize: 13, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(_tx('キャンセル')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF2A85),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(_tx('DLして展開')),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;

    _showBriefToast(_tx('$title をダウンロード中…'), seconds: 2);
    final reserved = await controller.reserveConcertTickets(zipFileName, cost);
    if (!reserved) {
      if (mounted) {
        _showBriefToast(_tx('チケットが足りません（必要: $cost枚）'), seconds: 2);
      }
      return;
    }
    final ok = await _downloadConcertWithProgress(zipFileName);
    if (!ok) {
      await controller.refundReservedConcertTickets(zipFileName);
      if (mounted) {
        _showBriefToast(
          _tx('ダウンロードを中断しました。保存済みデータから再開できます。チケットは返却しました。'),
          seconds: 3,
        );
      }
      return;
    }
    await controller.commitConcertTickets(zipFileName);
    final concertId =
        'concert_${zipFileName.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_')}';
    await controller.activateConcertSession(concertId, hours: 1);
    if (mounted) {
      _showBriefToast(_tx('$title に入場しました（1時間カウント開始）'), seconds: 2);
    }
  }

  Widget _buildConcertModeContent() {
    if (controller.isTicketBoothSelected) {
      final tickets = controller.validConcertTicketCount;
      final zips = controller.remoteZipNames;

      return ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF151522),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF00F0FF).withOpacity(0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_tx('所持チケット: $tickets枚（コンサートは入場後1時間で期限が切れます）'),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00F0FF),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFFF2A85),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      await _runSimulated30SecAdDialog(
                        onCompleted: () async {
                          await controller.grantConcertTicketFromAd();
                          if (mounted) {
                            _showBriefToast(_tx('チケットを1枚入手しました'), seconds: 2);
                          }
                        },
                      );
                    },
                    icon: const Icon(Icons.ondemand_video, size: 17),
                    label: Text(_tx('チケット1枚取得(30秒広告が流れます)'),
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(_tx('開催中のコンサート'),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: controller.isLoadingRemoteConcerts
                    ? null
                    : () => unawaited(controller.refreshRemoteConcertList()),
                icon: const Icon(Icons.refresh, color: Color(0xFF00F0FF)),
                tooltip: '一覧を更新',
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (controller.isLoadingRemoteConcerts)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (zips.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text(_tx('開催中のコンサートはありません。'),
                style: TextStyle(color: Colors.white60, fontSize: 13),
              ),
            )
          else
            ...zips.map((zipName) {
              final title = MuseumController.zipToConcertTitle(zipName);
              final cost = MuseumController.parseTicketCostFromName(zipName);
              final sizeBytes = controller.concertDisplaySizeBytes(zipName);
              final alreadyEntered = controller.isConcertAlreadyEntered(zipName);
              final progress = controller.concertDownloadProgress(zipName);
              final downloadedBytes = controller.concertDownloadBytes(zipName);
              final isFailed = controller.isConcertDownloadFailed(zipName);
              final isDownloading = downloadedBytes > 0 && progress < 1.0 && !isFailed;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF151522),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: alreadyEntered ? const Color(0xFF00F0FF).withOpacity(0.5) : Colors.white24),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Row(
                  children: [
                    if (isFailed) ...[
                      SizedBox(
                        width: 82,
                        child: FilledButton.tonal(
                          onPressed: () => _retryConcertDownload(zipName),
                          child: Text(_tx('再試行'), style: const TextStyle(fontSize: 11)),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: InkWell(
                        onTap: (alreadyEntered || isDownloading || isFailed) ? null : () => _confirmAndDownloadConcertZip(zipName),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(alreadyEntered ? '$title (入場中)' : title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              Text(
                                isFailed
                                    ? 'ダウンロード中断・保存済みデータから再開できます'
                                    : isDownloading
                                        ? 'ダウンロード中 ${_formatMegabytes(downloadedBytes)} / ${sizeBytes > 0 ? _formatMegabytes(sizeBytes) : "容量取得中"}'
                                        : 'チケット$cost枚消費  ${sizeBytes > 0 ? _formatBytes(sizeBytes) : "容量はダウンロード時に表示"}',
                                style: TextStyle(fontSize: 11.5, color: (isDownloading || isFailed) ? const Color(0xFFFFD54F) : const Color(0xFF00F0FF)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (!alreadyEntered && !isFailed) const Icon(Icons.chevron_right, color: Color(0xFF00F0FF)),
                  ],
                ),
              );
            }),
        ],
      );
    }

    final activePack = controller.concertPackById(controller.currentLabel.id);
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final isExpired = activePack != null && activePack.isSessionExpiredAt(nowMs);
    final stagePath = controller.activeConcertStageGifPath;
    final buttons = controller.currentLabel.buttons;
    final maxStageHeight = max<double>(
      140.0,
      min<double>(230.0, MediaQuery.of(context).size.height * 0.26),
    ).toDouble();

    return Column(
      children: [
        if (isExpired && activePack != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(10, 8, 10, 4),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF281522),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFF2A85), width: 1.5),
            ),
            child: Column(
              children: [
                Text(_tx('${MuseumController.formatTabDisplayName(activePack.tabName)} の入場期限（3日）が切れました'),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.redAccent,
                          side: const BorderSide(color: Colors.redAccent),
                        ),
                        onPressed: () => unawaited(
                          controller.deleteConcertPackAndTab(activePack.concertId),
                        ),
                        child: Text(_tx('削除（ZIP消去）')),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF00F0FF),
                          foregroundColor: Colors.black,
                        ),
                        onPressed: () async {
                          final ok = await controller.consumeConcertTickets(activePack.ticketCost);
                          if (!ok) {
                            _showBriefToast(_tx('チケットが足りません（必要: ${activePack.ticketCost}枚）'), seconds: 2);
                            return;
                          }
                          await controller.activateConcertSession(activePack.concertId, hours: 1);
                          if (mounted) {
                            _showBriefToast(_tx('1時間延長しました'), seconds: 2);
                          }
                        },
                        child: Text(_tx('更新（${activePack.ticketCost}枚で1時間延長）')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            children: [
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
                    Text(_tx('映像'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white70,
                      ),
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
        if (controller.concertStageVisible &&
            (stagePath != null || _concertVideoController?.value.isInitialized == true))
          Container(
            width: double.infinity,
            height: maxStageHeight,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.45),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF00F0FF).withOpacity(0.45),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _concertVideoController?.value.isInitialized == true
                  ? FittedBox(
                      fit: BoxFit.contain,
                      child: SizedBox(
                        width: _concertVideoController!.value.size.width,
                        height: _concertVideoController!.value.size.height,
                        child: VideoPlayer(_concertVideoController!),
                      ),
                    )
                  : _buildConcertMediaImage(
                      stagePath,
                      fit: BoxFit.contain,
                    ),
            ),
          ),
        const SizedBox(height: 6),
        Expanded(
          child: buttons.isEmpty
              ? Center(
                  child: Text(_tx('このコンサートに音声ボタンがありません。'),
                    style: TextStyle(color: Colors.white60),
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
                            onTap: () => _onConcertButtonPressed(btn),
                            child: _buildConcertMediaImage(
                              isOn
                                  ? (btn.activeAssetPath ?? 'concert_active.gif')
                                  : (btn.normalAssetPath ?? 'concert_normal.png'),
                              fit: BoxFit.contain,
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
    if (_showKpScreen) {
      return KpJarScreen(wallet: _kpWallet, selectedTab: _kpSelectedTabForHeader);
    }
    if (controller.currentMode == PlayMode.concert) {
      return _buildConcertModeContent();
    }
    if (controller.currentMode == PlayMode.dj ||
        controller.currentMode == PlayMode.myVoice) {
      return _buildDjKeyboardGrid();
    }
    return _buildStandardButtonsGrid();
  }

  Widget _buildNextPlacementTile() {
    final remaining = controller.currentLabel.remainingButtons;
    final isMyVoice = controller.currentMode == PlayMode.myVoice;
    final canAdd = remaining > 0 || isMyVoice;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _onPlaceButtonPressed,
      onLongPress: _showKpButtonSlotPurchaseDialog,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFF2A85).withOpacity(0.10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFFF2A85).withOpacity(0.9),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              canAdd ? Icons.add_circle_outline : Icons.lock_outline,
              size: 34,
              color: const Color(0xFFFF5C9E),
            ),
            const SizedBox(height: 5),
            Text(
              canAdd ? 'ここに配置' : '枠を追加',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (remaining > 0)
              Text(_tx('残り$remaining'),
                style: const TextStyle(color: Colors.white70, fontSize: 9),
              ),
          ],
        ),
      ),
    );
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
    final imagePath = isPlaying ? resolvedActive : resolvedNormal;
    final imageWidget = imagePath.startsWith('assets/')
        ? Image.asset(
            imagePath,
            fit: BoxFit.contain,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          )
        : Image.file(
            File(imagePath),
            fit: BoxFit.contain,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          );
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
        child: imageWidget,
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
        itemCount: buttons.length + 1,
        itemBuilder: (_, idx) {
          if (idx == buttons.length) return _buildNextPlacementTile();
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
      itemCount: buttons.length + (isSelDel ? 0 : 1),
      itemBuilder: (_, idx) {
        if (!isSelDel && idx == buttons.length) {
          return _buildNextPlacementTile();
        }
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

class _KpCottonSpendPainter extends CustomPainter {
  final int count;
  final int startBalance;
  final int colorIndex;
  final double progress;
  static const colors = <Color>[Color(0xFFFF536D),Color(0xFFFF9A50),Color(0xFFFFD45C),Color(0xFFB9E66A),Color(0xFF55D69A),Color(0xFF55D8D0),Color(0xFF62B9F5),Color(0xFF8D83F4),Color(0xFFC18AEF),Color(0xFFF18BC9)];
  const _KpCottonSpendPainter({required this.count,required this.startBalance,required this.colorIndex,required this.progress});
  @override
  void paint(Canvas canvas, Size size) {
    final rng=Random(startBalance+count+741);
    final n=count.clamp(1,36);
    for(var i=0;i<n;i++) {
      final x=size.width*.5+(rng.nextDouble()-.5)*size.width*.22;
      final delay=rng.nextDouble()*.35;
      final t=((progress-delay)/.65).clamp(0.0,1.0).toDouble();
      final y=size.height*.56-t*(size.height*.78);
      final drift=sin(progress*9+i*1.7)*28+(rng.nextDouble()-.5)*36;
      final radius=3.5+rng.nextDouble()*4.5;
      final color=colors[colorIndex%colors.length];
      final center=Offset(x+drift,y);
      final paint=Paint()..color=color.withOpacity((1-t*.25).clamp(0.0,1.0).toDouble());
      canvas.drawCircle(center, radius, paint);
      canvas.drawCircle(center.translate(-radius*.55,-radius*.2), radius*.62, paint);
      canvas.drawCircle(center.translate(radius*.52,-radius*.25), radius*.58, paint);
      canvas.drawCircle(center.translate(0,-radius*.55), radius*.42, Paint()..color=Colors.white.withOpacity(.55));
    }
  }
  @override
  bool shouldRepaint(covariant _KpCottonSpendPainter old)=>old.progress!=progress||old.count!=count||old.startBalance!=startBalance||old.colorIndex!=colorIndex;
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
    _applyWaveformSource();
  }

  @override
  void didUpdateWidget(covariant _AlignedRangeBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialWaveformBars != widget.initialWaveformBars) {
      _applyWaveformSource();
    }
  }

  void _applyWaveformSource() {
    if (widget.initialWaveformBars != null &&
        widget.initialWaveformBars!.isNotEmpty) {
      _waveformBars = widget.initialWaveformBars!;
    } else {
      _waveformBars = const [];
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
                            size: const Size(320, 36),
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

    // 実音声から抽出した波形がない場合、架空の波形は描画しない。
    if (bars.isEmpty) return;
    final effectiveBars = bars;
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
