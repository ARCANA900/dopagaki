import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sensors_plus/sensors_plus.dart';

class KpCreature {
  String name;
  final int createdAt;
  int touchCount;
  int? lastTouchAt;
  int? routeIndex;
  bool finalReached;
  Map<int, int> colorAmounts;

  KpCreature({
    required this.name,
    required this.createdAt,
    this.touchCount = 0,
    this.lastTouchAt,
    this.routeIndex,
    this.finalReached = false,
    Map<int, int>? colorAmounts,
  }) : colorAmounts = colorAmounts ?? <int, int>{};

  factory KpCreature.fromJson(Map<String, dynamic> json) {
    final rawColors = json['colorAmounts'];
    final colors = <int, int>{};
    if (rawColors is Map) {
      for (final entry in rawColors.entries) {
        final key = int.tryParse(entry.key.toString());
        final value = entry.value;
        if (key != null && value is num && value > 0) colors[key] = value.toInt();
      }
    }
    return KpCreature(
      name: (json['name'] as String?)?.trim().isNotEmpty == true
          ? (json['name'] as String).trim()
          : 'ケサランパサラン',
      createdAt: (json['createdAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch,
      touchCount: (json['touchCount'] as num?)?.toInt() ?? 0,
      lastTouchAt: (json['lastTouchAt'] as num?)?.toInt(),
      routeIndex: (json['routeIndex'] as num?)?.toInt(),
      finalReached: json['finalReached'] == true,
      colorAmounts: colors,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'createdAt': createdAt,
        'touchCount': touchCount,
        'lastTouchAt': lastTouchAt,
        'routeIndex': routeIndex,
        'finalReached': finalReached,
        'colorAmounts': colorAmounts.map((key, value) => MapEntry(key.toString(), value)),
      };
}

class KpWallet extends ChangeNotifier {
  static const _balanceKey = 'dopagaki_kp_balance_v1';
  static const _dayKey = 'dopagaki_kp_ad_day_v1';
  static const _viewsKey = 'dopagaki_kp_ad_views_v1';
  static const _transactionsKey = 'dopagaki_kp_iap_transactions_v1';
  static const _creaturesKey = 'dopagaki_kp_creatures_v1';

  // Google Play 側に登録済みの商品IDは変更せず、アプリ内の通貨表示だけKPにする。
  static const productIds = <String>[
    'dopagaki_cp_100',
    'dopagaki_cp_210',
    'dopagaki_cp_330',
    'dopagaki_cp_600',
  ];
  static const productKp = <String, int>{
    'dopagaki_cp_100': 100,
    'dopagaki_cp_210': 210,
    'dopagaki_cp_330': 330,
    'dopagaki_cp_600': 600,
  };

  static const colors = <Color>[
    Color(0xFFFF536D), Color(0xFFFF9A50), Color(0xFFFFD45C), Color(0xFFB9E66A),
    Color(0xFF55D69A), Color(0xFF55D8D0), Color(0xFF62B9F5), Color(0xFF8D83F4),
    Color(0xFFC18AEF), Color(0xFFF18BC9),
  ];

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;
  int balance = 0;
  int lastChangeStartBalance = 0;
  int lastDelta = 0;
  int lastChangeColorIndex = 0;
  int lastChangeTabIndex = 0;
  int selectedTabIndex = 0;
  int adViewsToday = 0;
  String _day = '';
  bool storeAvailable = false;
  bool loadingProducts = false;
  List<ProductDetails> products = [];
  String? lastMessage;
  final List<KpCreature> creatures = <KpCreature>[];
  final math.Random _random = math.Random();
  int _pendingPurchaseTabIndex = 0;

  int get remainingAds => math.max(0, 7 - _viewsForToday).toInt();
  int get _viewsForToday => _day == _dateKey(DateTime.now()) ? adViewsToday : 0;
  int get nextAdReward => _viewsForToday == 0 ? 30 : 15;
  int get tabCount => creatures.length;
  bool get canAddCreature => balance >= tabCount * 1000 + 1;
  int get nextCreatureUnlockBalance => tabCount * 1000 + 1;

  int localBalanceFor(int index) => math.max(0, balance - index * 1000).toInt();

  int stageFor(int index) {
    if (index < 0 || index >= creatures.length) return 0;
    final creature = creatures[index];
    if (creature.finalReached) return 4;
    final local = localBalanceFor(index);
    if (local < 100) return 0;
    if (local < 300) return 1;
    if (local < 600) return 2;
    if (local < 1000) return 3;
    return 4;
  }

  Color tintFor(int index) {
    if (index < 0 || index >= creatures.length) return Colors.white;
    final amounts = creatures[index].colorAmounts;
    var total = 0;
    var r = 0.0, g = 0.0, b = 0.0;
    for (final entry in amounts.entries) {
      if (entry.value <= 0) continue;
      final color = colors[entry.key % colors.length];
      total += entry.value;
      r += color.red * entry.value;
      g += color.green * entry.value;
      b += color.blue * entry.value;
    }
    if (total == 0) return Colors.white;
    return Color.fromARGB(255, (r / total).round(), (g / total).round(), (b / total).round());
  }

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    balance = math.max(0, prefs.getInt(_balanceKey) ?? 0).toInt();
    _day = prefs.getString(_dayKey) ?? '';
    adViewsToday = prefs.getInt(_viewsKey) ?? 0;
    final savedCreatures = prefs.getString(_creaturesKey);
    if (savedCreatures != null) {
      try {
        final decoded = jsonDecode(savedCreatures);
        if (decoded is List) {
          creatures
            ..clear()
            ..addAll(decoded.whereType<Map>().map((item) => KpCreature.fromJson(Map<String, dynamic>.from(item))));
        }
      } catch (_) {
        creatures.clear();
      }
    }
    if (creatures.isEmpty) {
      creatures.add(KpCreature(name: 'ケサランパサラン', createdAt: DateTime.now().millisecondsSinceEpoch));
    }
    selectedTabIndex = selectedTabIndex.clamp(0, creatures.length - 1).toInt();
    _refreshEvolution();
    await _saveCreatures(prefs);
    await _rollDayIfNeeded(prefs);
    _purchaseSub = _iap.purchaseStream.listen(
      _onPurchaseUpdates,
      onError: (Object error) {
        lastMessage = '購入状態を確認できませんでした。';
        notifyListeners();
      },
    );
    await loadProducts();
    notifyListeners();
  }

  Future<void> _saveCreatures([SharedPreferences? existingPrefs]) async {
    final prefs = existingPrefs ?? await SharedPreferences.getInstance();
    await prefs.setString(_creaturesKey, jsonEncode(creatures.map((item) => item.toJson()).toList()));
  }

  Future<void> _saveBalance([SharedPreferences? existingPrefs]) async {
    final prefs = existingPrefs ?? await SharedPreferences.getInstance();
    await prefs.setInt(_balanceKey, balance);
  }

  void _refreshEvolution() {
    for (var index = 0; index < creatures.length; index++) {
      final creature = creatures[index];
      if (creature.finalReached) continue;
      final local = localBalanceFor(index);
      if (local < 100) {
        // 100KP未満へ戻った場合だけ分岐を解除し、次回到達時に再抽選する。
        creature.routeIndex = null;
      } else if (creature.routeIndex == null) {
        creature.routeIndex = _selectEvolutionRoute(creature);
        // 100KP到達ごとに、次の分岐判定へ向けて接触回数をリセットする。
        creature.touchCount = 0;
        creature.lastTouchAt = DateTime.now().millisecondsSinceEpoch;
      }
      if (local >= 1000) creature.finalReached = true;
    }
  }

  int _selectEvolutionRoute(KpCreature creature) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final lastContact = creature.lastTouchAt ?? creature.createdAt;
    final idleHours = math.max(0, now - lastContact) / Duration.millisecondsPerHour;
    if (creature.touchCount >= 12) return 1; // 構いすぎると犬形態寄り
    if (creature.touchCount <= 2 && idleHours >= 6) return 0; // 長く構わないと猫形態寄り
    return _random.nextInt(5);
  }

  int addCreature(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || !canAddCreature) return -1;
    creatures.add(KpCreature(name: trimmed, createdAt: DateTime.now().millisecondsSinceEpoch));
    selectedTabIndex = creatures.length - 1;
    unawaited(_saveCreatures());
    notifyListeners();
    return selectedTabIndex;
  }

  Future<void> renameCreature(int index, String name) async {
    if (index < 0 || index >= creatures.length || name.trim().isEmpty) return;
    creatures[index].name = name.trim();
    await _saveCreatures();
    notifyListeners();
  }

  void selectTab(int index) {
    if (index < 0 || index >= creatures.length) return;
    selectedTabIndex = index;
    notifyListeners();
  }

  void recordInteraction([int? tabIndex]) {
    final index = tabIndex ?? selectedTabIndex;
    if (index < 0 || index >= creatures.length) return;
    final creature = creatures[index];
    creature.touchCount++;
    creature.lastTouchAt = DateTime.now().millisecondsSinceEpoch;
    unawaited(_saveCreatures());
  }

  void _addColoredCotton(int tabIndex, int amount) {
    if (amount <= 0 || tabIndex < 0 || tabIndex >= creatures.length) return;
    final colorIndex = _random.nextInt(colors.length);
    final creature = creatures[tabIndex];
    creature.colorAmounts[colorIndex] = (creature.colorAmounts[colorIndex] ?? 0) + amount;
    lastChangeColorIndex = colorIndex;
    lastChangeTabIndex = tabIndex;
  }

  void _removeColoredCotton(int tabIndex, int amount) {
    if (amount <= 0 || tabIndex < 0 || tabIndex >= creatures.length) return;
    final creature = creatures[tabIndex];
    var remaining = amount;
    final keys = creature.colorAmounts.keys.toList();
    if (keys.remove(lastChangeColorIndex)) keys.insert(0, lastChangeColorIndex);
    for (final key in keys) {
      if (remaining <= 0) break;
      final current = creature.colorAmounts[key] ?? 0;
      final removed = math.min(current, remaining).toInt();
      final next = current - removed;
      if (next <= 0) {
        creature.colorAmounts.remove(key);
      } else {
        creature.colorAmounts[key] = next;
      }
      remaining -= removed;
    }
    lastChangeColorIndex = keys.isEmpty ? 0 : keys.first;
    lastChangeTabIndex = tabIndex;
  }

  Future<void> _rollDayIfNeeded(SharedPreferences prefs) async {
    final today = _dateKey(DateTime.now());
    if (_day != today) {
      _day = today;
      adViewsToday = 0;
      await prefs.setString(_dayKey, _day);
      await prefs.setInt(_viewsKey, 0);
    }
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> loadProducts() async {
    loadingProducts = true;
    notifyListeners();
    try {
      storeAvailable = await _iap.isAvailable();
      if (storeAvailable) {
        final response = await _iap.queryProductDetails(productIds.toSet());
        products = response.productDetails;
        if (response.error != null) lastMessage = '購入商品を読み込めませんでした。';
      }
    } catch (_) {
      storeAvailable = false;
      lastMessage = '購入商品を読み込めませんでした。';
    } finally {
      loadingProducts = false;
      notifyListeners();
    }
  }

  Future<void> buy(ProductDetails product) async {
    lastMessage = null;
    _pendingPurchaseTabIndex = selectedTabIndex;
    await _iap.buyConsumable(purchaseParam: PurchaseParam(productDetails: product));
  }

  Future<bool> spend(int kp) async {
    if (kp <= 0 || balance < kp) return false;
    final prefs = await SharedPreferences.getInstance();
    lastChangeStartBalance = balance;
    lastDelta = -kp;
    balance -= kp;
    _removeColoredCotton(selectedTabIndex, kp);
    _refreshEvolution();
    await _saveBalance(prefs);
    await _saveCreatures(prefs);
    lastMessage = '$kp KPを使用しました。';
    notifyListeners();
    return true;
  }

  Future<void> grantTestPurchase(int kp) async {
    if (kp <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    lastChangeStartBalance = balance;
    lastDelta = kp;
    balance += kp;
    _addColoredCotton(selectedTabIndex, kp);
    _refreshEvolution();
    await _saveBalance(prefs);
    await _saveCreatures(prefs);
    lastMessage = '$kp KPを仮購入しました。';
    notifyListeners();
  }

  Future<bool> grantAdReward() async {
    final prefs = await SharedPreferences.getInstance();
    await _rollDayIfNeeded(prefs);
    if (adViewsToday >= 7) return false;
    final reward = nextAdReward;
    adViewsToday++;
    lastChangeStartBalance = balance;
    lastDelta = reward;
    balance += reward;
    _addColoredCotton(selectedTabIndex, reward);
    _refreshEvolution();
    await prefs.setString(_dayKey, _day);
    await prefs.setInt(_viewsKey, adViewsToday);
    await _saveBalance(prefs);
    await _saveCreatures(prefs);
    notifyListeners();
    return true;
  }

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> updates) async {
    final prefs = await SharedPreferences.getInstance();
    final processed = (prefs.getStringList(_transactionsKey) ?? <String>[]).toSet();
    for (final purchase in updates) {
      if (purchase.status == PurchaseStatus.purchased) {
        final transactionId = purchase.purchaseID ?? '${purchase.productID}_${purchase.transactionDate ?? ''}';
        final kp = productKp[purchase.productID] ?? 0;
        if (kp > 0 && !processed.contains(transactionId)) {
          lastChangeStartBalance = balance;
          lastDelta = kp;
          balance += kp;
          _addColoredCotton(_pendingPurchaseTabIndex, kp);
          _refreshEvolution();
          processed.add(transactionId);
          await _saveBalance(prefs);
          await _saveCreatures(prefs);
          await prefs.setStringList(_transactionsKey, processed.toList());
          lastMessage = '$kp KPを追加しました。';
          notifyListeners();
        }
      } else if (purchase.status == PurchaseStatus.error) {
        lastMessage = '購入できませんでした。';
      }
      if (purchase.pendingCompletePurchase) await _iap.completePurchase(purchase);
    }
  }

  @override
  void dispose() {
    _purchaseSub?.cancel();
    super.dispose();
  }
}

class KpJarScreen extends StatefulWidget {
  final KpWallet wallet;
  final int selectedTab;
  const KpJarScreen({super.key, required this.wallet, required this.selectedTab});

  @override
  State<KpJarScreen> createState() => _KpJarScreenState();
}

class _KpJarScreenState extends State<KpJarScreen> with SingleTickerProviderStateMixin {
  static const _rewardedTestAdUnit = 'ca-app-pub-3940256099942544/5224354917';
  late final AnimationController _motion;
  late final AnimationController _arrival;
  int _arrivalCount = 0;
  int _arrivalColor = 0;
  StreamSubscription<AccelerometerEvent>? _accelerometer;
  RewardedAd? _rewardedAd;
  double _tiltX = 0;
  double _tiltY = 0;
  Offset _touch = Offset.zero;
  bool _loadingAd = false;
  bool _adEarned = false;
  String? _rewardNotice;

  KpWallet get wallet => widget.wallet;

  @override
  void initState() {
    super.initState();
    wallet.selectTab(widget.selectedTab);
    _motion = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
    _arrival = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    wallet.addListener(_onWalletChanged);
    _arrival.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) setState(() => _arrivalCount = 0);
    });
    _accelerometer = accelerometerEventStream().listen((event) {
      if (!mounted) return;
      setState(() {
        _tiltX = (event.x / 8.0).clamp(-1.0, 1.0).toDouble();
        _tiltY = (event.y / 8.0).clamp(-1.0, 1.0).toDouble();
      });
    }, onError: (_) {});
    unawaited(_initializeAds());
  }

  @override
  void didUpdateWidget(covariant KpJarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedTab != widget.selectedTab) wallet.selectTab(widget.selectedTab);
  }

  void _onWalletChanged() {
    if (wallet.lastDelta > 0) {
      final delta = wallet.lastDelta;
      wallet.lastDelta = 0;
      _arrival.stop();
      _arrivalCount = math.min(delta, 36).toInt();
      _arrivalColor = wallet.lastChangeColorIndex;
      if (mounted) setState(() => _rewardNotice = '$delta KP獲得');
      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        setState(() => _rewardNotice = null);
        _arrival.forward(from: 0);
      });
    }
    if (mounted) setState(() {});
  }

  Future<void> _initializeAds() async {
    try { await MobileAds.instance.initialize(); } catch (_) {}
    _loadRewardedAd();
  }

  void _loadRewardedAd() {
    if (_loadingAd || wallet.remainingAds == 0) return;
    _loadingAd = true;
    RewardedAd.load(
      adUnitId: _rewardedTestAdUnit,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd?.dispose();
          _rewardedAd = ad;
          _loadingAd = false;
          if (mounted) setState(() {});
        },
        onAdFailedToLoad: (_) {
          _loadingAd = false;
          if (mounted) setState(() {});
        },
      ),
    );
  }

  Future<void> _confirmAndShowAd() async {
    if (wallet.remainingAds <= 0) return;
    final reward = wallet.nextAdReward;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('広告視聴の確認'),
        content: Text('30秒広告を最後まで視聴すると、$reward KP獲得できます。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('視聴')),
        ],
      ),
    );
    if (accepted != true || !mounted) return;
    final ad = _rewardedAd;
    if (ad == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('広告を準備できません。少し待ってからお試しください。')));
      _loadRewardedAd();
      return;
    }
    _rewardedAd = null;
    _adEarned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (_adEarned && mounted) unawaited(wallet.grantAdReward());
        _loadRewardedAd();
      },
      onAdFailedToShowFullScreenContent: (ad, _) { ad.dispose(); _loadRewardedAd(); },
    );
    await ad.show(onUserEarnedReward: (_, __) { _adEarned = true; });
  }

  Future<void> _showPurchaseDialog() async {
    if (!mounted) return;
    final options = await showDialog<({ProductDetails? product, int kp, String price})>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('KPを購入'),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final entry in const [(100, '100円', 'dopagaki_cp_100'), (210, '200円', 'dopagaki_cp_210'), (330, '300円', 'dopagaki_cp_330'), (600, '500円', 'dopagaki_cp_600')])
                _purchaseOption(context, entry.$3, testMode: true),
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('テストモード：仮購入できます（実際の決済は行いません）。', style: TextStyle(fontSize: 12, color: Colors.amber)),
              ),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('閉じる'))],
      ),
    );
    if (options == null || !mounted) return;
    final kp = options.kp;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('購入内容の確認'),
        content: Text('$kp KP\n価格：${options.price}\n\nGoogleでの返金のルールをご確認ください。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('購入')),
        ],
      ),
    );
    if (confirmed == true) {
      if (options.product == null) {
        await wallet.grantTestPurchase(kp);
      } else {
        try { await wallet.buy(options.product!); }
        catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('購入を開始できませんでした。'))); }
      }
    }
  }

  Widget _purchaseOption(BuildContext context, String id, {required bool testMode}) {
    final kp = KpWallet.productKp[id]!;
    ProductDetails? product;
    for (final item in wallet.products) { if (item.id == id) product = item; }
    const prices = <String, String>{'dopagaki_cp_100':'100円','dopagaki_cp_210':'200円','dopagaki_cp_330':'300円','dopagaki_cp_600':'500円'};
    final selectedProduct = product;
    final price = selectedProduct?.price ?? prices[id]!;
    return ListTile(
      dense: true,
      title: Text('$kp KP'),
      trailing: Text(price),
      enabled: selectedProduct != null || testMode,
      onTap: selectedProduct == null && !testMode ? null : () => Navigator.pop(context, (product: selectedProduct, kp: kp, price: price)),
    );
  }

  @override
  void dispose() {
    _accelerometer?.cancel();
    wallet.removeListener(_onWalletChanged);
    _motion.dispose();
    _arrival.dispose();
    _rewardedAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([wallet, _motion, _arrival]),
      builder: (context, _) {
        if (wallet.tabCount == 0) {
          return const Center(child: CircularProgressIndicator());
        }
        final selectedTab = widget.selectedTab.clamp(0, wallet.tabCount - 1).toInt();
        final localBalance = wallet.localBalanceFor(selectedTab);
        return Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 2, 8, 4),
                child: GestureDetector(
                  onTap: () => wallet.recordInteraction(selectedTab),
                  onTapDown: (details) {
                    setState(() { _touch = details.localPosition; _tiltX = details.localPosition.dx < 0 ? -1 : 1; _tiltY = -0.7; });
                  },
                  onTapUp: (_) => Future<void>.delayed(const Duration(milliseconds: 450), () { if (mounted) setState(() => _touch = Offset.zero); }),
                  onPanStart: (details) { wallet.recordInteraction(selectedTab); setState(() => _touch = details.localPosition); },
                  onPanEnd: (_) => Future<void>.delayed(const Duration(milliseconds: 650), () { if (mounted) setState(() => _touch = Offset.zero); }),
                  onPanUpdate: (details) => setState(() {
                    _touch = details.localPosition;
                    _tiltX = (details.delta.dx / 5).clamp(-1.0, 1.0).toDouble();
                    _tiltY = (details.delta.dy / 5).clamp(-1.0, 1.0).toDouble();
                  }),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomPaint(
                        painter: _KesaranJarPainter(
                          stage: wallet.stageFor(selectedTab),
                          localBalance: localBalance,
                          routeIndex: wallet.creatures[selectedTab].routeIndex,
                          tint: wallet.tintFor(selectedTab),
                          progress: _motion.value,
                          arrivalProgress: _arrival.value,
                          arrivalCount: _arrivalCount,
                          arrivalColor: KpWallet.colors[_arrivalColor % KpWallet.colors.length],
                          tiltX: _tiltX,
                          tiltY: _tiltY,
                          touch: _touch,
                        ),
                        child: const SizedBox.expand(),
                      ),
                      if (_rewardNotice != null)
                        Center(
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: const Color(0xDD10152B), borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFFFD66B), width: 1.5)),
                            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14), child: Text(_rewardNotice!, style: const TextStyle(color: Color(0xFFFFD66B), fontSize: 22, fontWeight: FontWeight.bold))),
                          ),
                        ),
                      Positioned(
                        left: 14,
                        right: 14,
                        bottom: 10,
                        child: Text(
                          '成長段階 ${wallet.stageFor(selectedTab)}/4　・　この個体の累計 ${localBalance} KP',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white70, fontSize: 11, shadows: [Shadow(color: Colors.black, blurRadius: 4)]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 2, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: wallet.remainingAds == 0 ? null : _confirmAndShowAd,
                      icon: const Icon(Icons.ondemand_video, size: 18),
                      label: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('30秒広告で貯める', maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text('${wallet.nextAdReward} KP・${wallet.remainingAds}/7', style: const TextStyle(fontSize: 10)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: OutlinedButton.icon(onPressed: _showPurchaseDialog, icon: const Icon(Icons.shopping_bag_outlined, size: 18), label: const Text('購入'))),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _KesaranJarPainter extends CustomPainter {
  final int stage;
  final int localBalance;
  final int? routeIndex;
  final Color tint;
  final double progress;
  final double arrivalProgress;
  final int arrivalCount;
  final Color arrivalColor;
  final double tiltX;
  final double tiltY;
  final Offset touch;

  const _KesaranJarPainter({
    required this.stage,
    required this.localBalance,
    required this.routeIndex,
    required this.tint,
    required this.progress,
    required this.arrivalProgress,
    required this.arrivalCount,
    required this.arrivalColor,
    required this.tiltX,
    required this.tiltY,
    required this.touch,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final jarRect = Rect.fromLTWH(size.width * .025, 2, size.width * .95, size.height - 4);
    final jar = RRect.fromRectAndRadius(jarRect, const Radius.circular(24));
    canvas.drawRRect(jar, Paint()..color = const Color(0x3329DDF2));
    canvas.drawRRect(jar, Paint()..color = const Color(0xAA9DEEFF)..style = PaintingStyle.stroke..strokeWidth = 2.2);
    final neck = Rect.fromLTWH(size.width * .20, 0, size.width * .60, 15);
    canvas.drawRRect(RRect.fromRectAndRadius(neck, const Radius.circular(5)), Paint()..color = const Color(0x554FEAFF));
    final inner = Rect.fromLTWH(size.width * .055, size.height * .045, size.width * .89, size.height * .86);
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(inner, const Radius.circular(18)));

    final growth = stage >= 4 ? 1.0 : (localBalance / 1000.0).clamp(0.0, 1.0).toDouble();
    final pulse = math.sin(progress * math.pi * 2) * 2.2;
    final bodyRadius = (math.min(size.width * .235, size.height * .205) * (.60 + growth * .48) + pulse).toDouble();
    final touchX = touch == Offset.zero ? 0.0 : (touch.dx - size.width * .5) * .018;
    final touchY = touch == Offset.zero ? 0.0 : (touch.dy - size.height * .56) * .018;
    final center = Offset(size.width * .5 + tiltX * 8 + touchX, size.height * .56 + tiltY * 5 + touchY + math.sin(progress * math.pi * 2) * 4);

    // KP獲得時、瓶の口から小さな綿が降りて本体へ吸収される。
    if (arrivalCount > 0) {
      final rng = math.Random(8107);
      for (var i = 0; i < arrivalCount; i++) {
        final x = inner.left + rng.nextDouble() * inner.width;
        final delay = rng.nextDouble() * .42;
        final t = ((arrivalProgress - delay) / .72).clamp(0.0, 1.0).toDouble();
        final y = inner.top - 18 + t * (center.dy - inner.top + 18);
        final radius = 3.0 + rng.nextDouble() * 3.5;
        final puff = Paint()..color = arrivalColor.withOpacity((1 - t * .28).clamp(0.0, 1.0).toDouble());
        canvas.drawCircle(Offset(x + math.sin(progress * 8 + i) * 7, y), radius, puff);
        canvas.drawCircle(Offset(x + 3, y - 2), radius * .55, Paint()..color = Colors.white.withOpacity(.7));
      }
    }

    // ふわふわした輪郭を少数の毛束で描き、個別の大量パーティクルは保持しない。
    final fluff = Paint()..color = Color.lerp(Colors.white, tint, .42)!;
    final rng = math.Random(4591 + (routeIndex ?? 0) * 31);
    for (var i = 0; i < 58; i++) {
      final angle = math.pi * 2 * i / 58;
      final wobble = math.sin(progress * math.pi * 2 + i * .7) * 2.4;
      final rr = bodyRadius * (1.0 + .045 * math.sin(i * 2.17)) + wobble;
      final p = Offset(center.dx + math.cos(angle) * rr, center.dy + math.sin(angle) * rr);
      canvas.drawCircle(p, bodyRadius * (.10 + rng.nextDouble() * .035), fluff);
    }
    final bodyRect = Rect.fromCircle(center: center, radius: bodyRadius);
    final bodyPaint = Paint()
      ..shader = RadialGradient(colors: [Color.lerp(Colors.white, tint, .12)!, Color.lerp(Colors.white, tint, .52)!, Color.lerp(const Color(0xFFEDEBFF), tint, .32)!], stops: const [0, .62, 1])
          .createShader(bodyRect);
    canvas.drawCircle(center, bodyRadius, bodyPaint);

    // 5つの進化ルート。最初の2つは猫・犬。残りは耳や頭頂部の形が異なる綿の姿。
    final route = routeIndex ?? 2;
    final featurePaint = Paint()..color = Color.lerp(Colors.white, tint, .38)!;
    if (route == 0) {
      _drawEar(canvas, center.translate(-bodyRadius * .52, -bodyRadius * .70), bodyRadius * .34, featurePaint, pointed: true);
      _drawEar(canvas, center.translate(bodyRadius * .52, -bodyRadius * .70), bodyRadius * .34, featurePaint, pointed: true);
    } else if (route == 1) {
      canvas.save();
      canvas.translate(center.dx - bodyRadius * .72, center.dy - bodyRadius * .34);
      canvas.rotate(-.45);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: bodyRadius * .52, height: bodyRadius * 1.05), featurePaint);
      canvas.restore();
      canvas.save();
      canvas.translate(center.dx + bodyRadius * .72, center.dy - bodyRadius * .34);
      canvas.rotate(.45);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: bodyRadius * .52, height: bodyRadius * 1.05), featurePaint);
      canvas.restore();
    } else if (route == 2) {
      canvas.drawCircle(center.translate(-bodyRadius * .62, -bodyRadius * .62), bodyRadius * .24, featurePaint);
      canvas.drawCircle(center.translate(bodyRadius * .62, -bodyRadius * .62), bodyRadius * .24, featurePaint);
    } else if (route == 3) {
      final tuft = Path()..moveTo(center.dx - bodyRadius * .28, center.dy - bodyRadius * .72)..quadraticBezierTo(center.dx - bodyRadius * .55, center.dy - bodyRadius * 1.35, center.dx - bodyRadius * .04, center.dy - bodyRadius * 1.02)..quadraticBezierTo(center.dx + bodyRadius * .18, center.dy - bodyRadius * 1.32, center.dx + bodyRadius * .28, center.dy - bodyRadius * .72)..close();
      canvas.drawPath(tuft, featurePaint);
    } else {
      _drawEar(canvas, center.translate(-bodyRadius * .48, -bodyRadius * .68), bodyRadius * .30, featurePaint, pointed: true);
      _drawEar(canvas, center.translate(bodyRadius * .48, -bodyRadius * .68), bodyRadius * .30, featurePaint, pointed: true);
      canvas.drawCircle(center.translate(0, -bodyRadius * .88), bodyRadius * .12, Paint()..color = const Color(0xFFFFE28A));
    }

    final eyePaint = Paint()..color = const Color(0xFF55465D)..strokeWidth = math.max(1.5, bodyRadius * .045).toDouble()..strokeCap = StrokeCap.round;
    final eyeY = center.dy - bodyRadius * .05;
    canvas.drawCircle(Offset(center.dx - bodyRadius * .30, eyeY), bodyRadius * .055, eyePaint);
    canvas.drawCircle(Offset(center.dx + bodyRadius * .30, eyeY), bodyRadius * .055, eyePaint);
    final mouth = Path()..moveTo(center.dx - bodyRadius * .09, center.dy + bodyRadius * .20)..quadraticBezierTo(center.dx, center.dy + bodyRadius * .29, center.dx + bodyRadius * .09, center.dy + bodyRadius * .20);
    canvas.drawPath(mouth, Paint()..color = const Color(0xFF8C6374)..style = PaintingStyle.stroke..strokeWidth = math.max(1.2, bodyRadius * .025).toDouble()..strokeCap = StrokeCap.round);

    // 瓶のガラス反射。
    final shine = Paint()..color = const Color(0x44FFFFFF)..strokeWidth = 3..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(size.width * .075, 28), Offset(size.width * .075, size.height * .55), shine);
    canvas.restore();
  }

  void _drawEar(Canvas canvas, Offset base, double radius, Paint paint, {required bool pointed}) {
    final path = Path()
      ..moveTo(base.dx - radius * .55, base.dy + radius * .55)
      ..quadraticBezierTo(base.dx - radius * .62, base.dy - radius * .55, base.dx, base.dy - radius)
      ..quadraticBezierTo(base.dx + radius * .62, base.dy - radius * .55, base.dx + radius * .55, base.dy + radius * .55)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _KesaranJarPainter oldDelegate) => true;
}
