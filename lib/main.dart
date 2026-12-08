Widget _buildTopHeader() {
  if (controller.isFullScreen) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      color: const Color(0xFF12121D),
      child: Row(
        children: [
          // ① 全画面時の左上ハンバーガーボタン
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
        ],
      ),
    );
  }

  final activeTabId = controller.currentLabel.id;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: const BoxDecoration(
      color: Color(0xFF12121D),
      border: Border(bottom: BorderSide(color: Colors.white12)),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          height: 24,
          child: Row(
            children: [
              // ② 通常時の左上ハンバーガーボタン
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
                onTap: () {
                  controller.toggleFullScreen();
                  _applySystemUi(controller.isFullScreen);
                },
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.fullscreen, size: 17, color: Color(0xFF00F0FF)),
                    SizedBox(width: 2),
                    Text(
                      '全画面',
                      style: TextStyle(fontSize: 11, color: Color(0xFF00F0FF)),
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
                  final openClip = await controller.setPlayMode(mode);
                  if (openClip && mounted) {
                    await _showRevivalClippingModal();
                  }
                },
                // ③ モードボタンの長押しで説明ダイアログを開く
                onLongPress: () {
                  HapticFeedback.mediumImpact();
                  _showModeDescriptionDialog(mode);
                },
                child: Container(
                  width: 88,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFFFF2A85)
                        : const Color(0xFF1E1E2E),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selected
                          ? const Color(0xFFFF2A85)
                          : Colors.white24,
                    ),
                  ),
                  child: Text(
                    _modeLabel(mode),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.w600,
                    ),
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
                    return GestureDetector(
                      onTap: () => controller.selectLabel(tab.id),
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
                          tab.name,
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

String _modeDescription(PlayMode mode) {
  switch (mode) {
    case PlayMode.single:
      return 'ボタンをタップすると、現在再生中の音を自動で停止し、新しくタップした音だけを単独で再生します。';
    case PlayMode.multi:
      return '最大5つまでの音声を同時に重ねて再生できます。複数のSEやボイスを組み合わせて鳴らしたい時に最適です。';
    case PlayMode.autoTimer:
      return '設定した間隔（3秒〜120秒）ごとに、現在のタブ内にあるボタンからランダムで自動再生を行います。';
    case PlayMode.dj:
      return '2つのターンテーブル（A/B）に音源を割り当ててスクラッチや速度変化、専用キーボードでの演奏が楽しめるモードです。';
    case PlayMode.revival:
      return '録音バッファから切り出した音声や、過去のアーカイブ音源を展示・再生する特別モードです。';
  }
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
        style: const TextStyle(
          fontSize: 13.5,
          height: 1.6,
          color: Colors.white70,
        ),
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

Future<void> _showAppGuideDialog() async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF151522),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFF00F0FF), width: 1.2),
      ),
      title: const Row(
        children: [
          Icon(Icons.album, color: Color(0xFF00F0FF), size: 22),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'ドパガキミュージアム ガイド',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildGuideSection(
              '1. 音源の配置と録音',
              '右下の「ボタン配置」から手持ちの音声ファイルを追加できます。また、「録音」ボタンで端末の音声を録り、そのままボタン化することも可能です。',
            ),
            const SizedBox(height: 12),
            _buildGuideSection(
              '2. ドパガキ機能（ランダム区間再生）',
              '各ボタン右上の「⋮」メニューから設定を開き、ドパガキ機能をONにすると、指定した開始〜終了位置の間で毎回ランダムな位置から再生されます。',
            ),
            const SizedBox(height: 12),
            _buildGuideSection(
              '3. ボタンの並び替え',
              '配置したボタンを長押ししてドラッグすると、好きな位置へ自由に並び替えられます。',
            ),
            const SizedBox(height: 12),
            _buildGuideSection(
              '4. プレイモードの切り替え',
              '上部のモードボタンをタップで切り替え、長押しすると各モードの詳しい説明を確認できます。',
            ),
          ],
        ),
      ),
      actions: [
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
  );
}

Widget _buildGuideSection(String heading, String body) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        heading,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.bold,
          color: Color(0xFF00F0FF),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        body,
        style: const TextStyle(
          fontSize: 12.5,
          height: 1.5,
          color: Colors.white70,
        ),
      ),
    ],
  );
}
