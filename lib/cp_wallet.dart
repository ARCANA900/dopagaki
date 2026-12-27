import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sensors_plus/sensors_plus.dart';

class CpWallet extends ChangeNotifier {
  static const _balanceKey = 'dopagaki_cp_balance_v1';
  static const _dayKey = 'dopagaki_cp_ad_day_v1';
  static const _viewsKey = 'dopagaki_cp_ad_views_v1';
  static const _transactionsKey = 'dopagaki_cp_iap_transactions_v1';
  static const productIds = <String>[
    'dopagaki_cp_100',
    'dopagaki_cp_210',
    'dopagaki_cp_330',
    'dopagaki_cp_600',
  ];
  static const productCp = <String, int>{
    'dopagaki_cp_100': 100,
    'dopagaki_cp_210': 210,
    'dopagaki_cp_330': 330,
    'dopagaki_cp_600': 600,
  };

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;
  int balance = 0;
  int lastChangeStartBalance = 0;
  int lastDelta = 0;
  int adViewsToday = 0;
  String _day = '';
  bool storeAvailable = false;
  bool loadingProducts = false;
  List<ProductDetails> products = [];
  String? lastMessage;

  int get remainingAds => math.max(0, 7 - _viewsForToday).toInt();
  int get _viewsForToday => _day == _dateKey(DateTime.now()) ? adViewsToday : 0;
  int get nextAdReward => _viewsForToday == 0 ? 30 : 15;
  int get tabCount => math.max(1, (balance + 1999) ~/ 2000).toInt();
  int petalsInTab(int index) => (balance - index * 2000).clamp(0, 2000).toInt();

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    balance = math.max(0, prefs.getInt(_balanceKey) ?? 0).toInt();
    _day = prefs.getString(_dayKey) ?? '';
    adViewsToday = prefs.getInt(_viewsKey) ?? 0;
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
        if (response.error != null) {
          lastMessage = '購入商品を読み込めませんでした。';
        }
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
    await _iap.buyConsumable(purchaseParam: PurchaseParam(productDetails: product));
  }

  Future<bool> spend(int cp) async {
    if (cp <= 0 || balance < cp) return false;
    final prefs = await SharedPreferences.getInstance();
    lastChangeStartBalance = balance;
    lastDelta = -cp;
    balance -= cp;
    await prefs.setInt(_balanceKey, balance);
    lastMessage = '$cp CPを使用しました。';
    notifyListeners();
    return true;
  }

  Future<void> grantTestPurchase(int cp) async {
    if (cp <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    lastChangeStartBalance = balance;
    lastDelta = cp;
    balance += cp;
    await prefs.setInt(_balanceKey, balance);
    lastMessage = '$cp CPを仮購入しました。';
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
    await prefs.setString(_dayKey, _day);
    await prefs.setInt(_viewsKey, adViewsToday);
    await prefs.setInt(_balanceKey, balance);
    notifyListeners();
    return true;
  }

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> updates) async {
    final prefs = await SharedPreferences.getInstance();
    final processed = (prefs.getStringList(_transactionsKey) ?? <String>[]).toSet();
    for (final purchase in updates) {
      if (purchase.status == PurchaseStatus.purchased) {
        final transactionId = purchase.purchaseID ??
            '${purchase.productID}_${purchase.transactionDate ?? ''}';
        final cp = productCp[purchase.productID] ?? 0;
        if (cp > 0 && !processed.contains(transactionId)) {
          // Google Play の購入完了通知を受け取った後だけ残高へ反映する。
          lastChangeStartBalance = balance;
          lastDelta = cp;
          balance += cp;
          processed.add(transactionId);
          await prefs.setInt(_balanceKey, balance);
          await prefs.setStringList(_transactionsKey, processed.toList());
          lastMessage = '$cp CPを追加しました。';
          notifyListeners();
        }
      } else if (purchase.status == PurchaseStatus.error) {
        lastMessage = '購入できませんでした。';
      }
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  @override
  void dispose() {
    _purchaseSub?.cancel();
    super.dispose();
  }
}

class CpJarScreen extends StatefulWidget {
  final CpWallet wallet;
  final int selectedTab;
  const CpJarScreen({super.key, required this.wallet, required this.selectedTab});

  @override
  State<CpJarScreen> createState() => _CpJarScreenState();
}

class _CpJarScreenState extends State<CpJarScreen> with SingleTickerProviderStateMixin {
  static const _rewardedTestAdUnit = 'ca-app-pub-3940256099942544/5224354917';
  static const _colors = <Color>[
    Color(0xFFFF304F), Color(0xFFFF7138), Color(0xFFFFB52E), Color(0xFFFFE34D),
    Color(0xFFB7E34B), Color(0xFF39C96B), Color(0xFF32D4C8), Color(0xFF38A7F5),
    Color(0xFF7359E8), Color(0xFFE66BCB),
  ];
  late final AnimationController _motion;
  late final AnimationController _rain;
  int _rainCount = 0;
  StreamSubscription<AccelerometerEvent>? _accelerometer;
  RewardedAd? _rewardedAd;
  double _tiltX = 0;
  double _tiltY = 0;
  Offset _touch = Offset.zero;
  bool _loadingAd = false;
  bool _adEarned = false;
  String? _rewardNotice;

  CpWallet get wallet => widget.wallet;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();
    _rain = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
    wallet.addListener(_onWalletChanged);
    _rain.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) setState(() => _rainCount = 0);
    });
    _accelerometer = accelerometerEventStream().listen((event) {
      if (!mounted) return;
      setState(() {
        _tiltX = (event.x / 6.0).clamp(-1.0, 1.0).toDouble();
        _tiltY = (event.y / 6.0).clamp(-1.0, 1.0).toDouble();
      });
    }, onError: (_) {});
    unawaited(_initializeAds());
  }

  void _onWalletChanged() {
    if (wallet.lastDelta > 0) {
      final delta = wallet.lastDelta;
      wallet.lastDelta = 0;
      _rain.stop();
      _rainCount = 0;
      if (mounted) setState(() => _rewardNotice = '$delta CP獲得');
      Future<void>.delayed(const Duration(seconds: 1), () {
        if (!mounted) return;
        setState(() {
          _rewardNotice = null;
          _rainCount = delta;
        });
        _rain.forward(from: 0);
      });
    }
    if (mounted) setState(() {});
  }

  Future<void> _initializeAds() async {
    try {
      await MobileAds.instance.initialize();
    } catch (_) {}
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
        content: Text('30秒広告を最後まで視聴すると、$reward CP獲得できます。'),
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
        if (_adEarned && mounted) {
          // 広告画面が閉じてから報酬を確定し、ログと花弁演出を開始する。
          unawaited(wallet.grantAdReward());
        }
        _loadRewardedAd();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _loadRewardedAd();
      },
    );
    await ad.show(onUserEarnedReward: (_, __) {
      _adEarned = true;
    });
  }

  void _showRewardNotice() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CPを獲得しました。')));
  }

  Future<void> _showPurchaseDialog() async {
    if (!mounted) return;
    final options = await showDialog<({ProductDetails? product, int cp, String price})>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('CPを購入'),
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
    final cp = options.cp;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('購入内容の確認'),
        content: Text('$cp CP\n価格：${options.price}\n\nGoogleでの返金のルールをご確認ください。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('キャンセル')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('購入')),
        ],
      ),
    );
    if (confirmed == true) {
      if (options.product == null) {
        await wallet.grantTestPurchase(cp);
      } else {
        try {
          await wallet.buy(options.product!);
        } catch (_) {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('購入を開始できませんでした。')));
        }
      }
    }
  }

  Widget _purchaseOption(BuildContext context, String id, {required bool testMode}) {
    final cp = CpWallet.productCp[id]!;
    ProductDetails? product;
    for (final item in wallet.products) {
      if (item.id == id) product = item;
    }
    const prices = <String, String>{'dopagaki_cp_100':'100円','dopagaki_cp_210':'200円','dopagaki_cp_330':'300円','dopagaki_cp_600':'500円'};
    final selectedProduct = product;
    final price = selectedProduct?.price ?? prices[id]!;
    return ListTile(
      dense: true,
      title: Text('$cp CP'),
      trailing: Text(price),
      enabled: selectedProduct != null || testMode,
      onTap: selectedProduct == null && !testMode ? null : () => Navigator.pop(context, (product: selectedProduct, cp: cp, price: price)),
    );
  }

  @override
  void dispose() {
    _accelerometer?.cancel();
    wallet.removeListener(_onWalletChanged);
    _motion.dispose();
    _rain.dispose();
    _rewardedAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([wallet, _motion, _rain]),
      builder: (context, _) {
        final selectedTab = widget.selectedTab.clamp(0, wallet.tabCount - 1).toInt();
        final count = wallet.petalsInTab(selectedTab);
        return Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 2, 8, 4),
                child: GestureDetector(
                  onTapDown: (details) => setState(() {
                    _touch = details.localPosition;
                    _tiltX = details.localPosition.dx < 0 ? -1 : 1;
                    _tiltY = -1;
                  }),
                  onTapUp: (_) => Future<void>.delayed(const Duration(milliseconds: 450), () { if (mounted) setState(() => _touch = Offset.zero); }),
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
                    painter: _PetalJarPainter(
                      count: (count - _rainCount).clamp(0, 2000),
                      colors: _colors,
                      progress: _motion.value,
                      rainProgress: _rain.value,
                      rainCount: _rainCount,
                      rainStartIndex: wallet.lastChangeStartBalance,
                      tiltX: _tiltX,
                      tiltY: _tiltY,
                      touch: _touch,
                    ),
                    child: const SizedBox.expand(),
                      ),
                      if (_rewardNotice != null)
                        Center(child: DecoratedBox(
                          decoration: BoxDecoration(color: const Color(0xDD10152B), borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFFFD66B), width: 1.5)),
                          child: Padding(padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14), child: Text(_rewardNotice!, style: const TextStyle(color: Color(0xFFFFD66B), fontSize: 22, fontWeight: FontWeight.bold))),
                        )),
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
                          Text('${wallet.nextAdReward} CP・${wallet.remainingAds}/7', style: const TextStyle(fontSize: 10)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _showPurchaseDialog,
                      icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                      label: const Text('購入'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PetalJarPainter extends CustomPainter {
  final int count;
  final List<Color> colors;
  final double progress;
  final double rainProgress;
  final int rainCount;
  final int rainStartIndex;
  final double tiltX;
  final double tiltY;
  final Offset touch;
  _PetalJarPainter({required this.count, required this.colors, required this.progress, required this.rainProgress, required this.rainCount, required this.rainStartIndex, required this.tiltX, required this.tiltY, required this.touch});

  @override
  void paint(Canvas canvas, Size size) {
    final jar = RRect.fromRectAndRadius(Rect.fromLTWH(size.width * .025, 2, size.width * .95, size.height - 4), const Radius.circular(24));
    final glass = Paint()..color = const Color(0x3329DDF2)..style = PaintingStyle.fill;
    canvas.drawRRect(jar, glass);
    final outline = Paint()..color = const Color(0xAA9DEEFF)..style = PaintingStyle.stroke..strokeWidth = 2.2;
    canvas.drawRRect(jar, outline);
    final neck = Rect.fromLTWH(size.width * .20, 0, size.width * .60, 15);
    canvas.drawRRect(RRect.fromRectAndRadius(neck, const Radius.circular(5)), Paint()..color = const Color(0x554FEAFF));

    final inner = Rect.fromLTWH(size.width * .055, size.height * .045, size.width * .89, size.height * .86);
    final clip = Path()..addRRect(RRect.fromRectAndRadius(inner, const Radius.circular(18)));
    canvas.save();
    canvas.clipPath(clip);
    final rng = math.Random(7291);
    final visibleCount = count.clamp(0, 2000);
    final fillRatio = visibleCount / 2000.0 * .80;
    for (var i = 0; i < visibleCount; i++) {
      final x = rng.nextDouble();
      final y = rng.nextDouble();
      final petalY = y * fillRatio;
      final drift = math.sin(progress * math.pi * 2.0 + i * .17) * .035 + math.sin(progress * math.pi * 5.0 + i * .071) * .018;
      var px = inner.left + (x + tiltX * .16 + drift).clamp(.015, .985).toDouble() * inner.width;
      var py = inner.bottom - (petalY / .80) * (inner.height * fillRatio) + tiltY * inner.height * .20 + math.cos(progress * math.pi * 2.0 + i * .11) * 9 + math.sin(progress * math.pi * 4.0 + i * .037) * 5;
      final touchDx = px - touch.dx;
      final touchDy = py - touch.dy;
      final touchDistance = math.sqrt(touchDx * touchDx + touchDy * touchDy);
      if (touch != Offset.zero && touchDistance < 125 && touchDistance > 0.1) {
        final push = (125 - touchDistance) * .85;
        px += touchDx / touchDistance * push;
        py += touchDy / touchDistance * push;
      }
      final color = colors[i % colors.length];
      final paint = Paint()..color = color.withOpacity(.92);
      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(math.sin(progress * math.pi * 2.0 + i * .23) * 1.25 + tiltX * 1.4 + math.cos(progress * math.pi * 4.0 + i) * .35);
      final w = math.max(3.0, size.width * .012).toDouble();
      final h = w * 1.65;
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: w, height: h), paint);
      canvas.restore();
    }
    // 獲得時は新しく加わった花弁が瓶の口から落ちる演出を重ねる。
    if (rainCount > 0) {
      final rainRng = math.Random(rainStartIndex + 991);
      for (var i = 0; i < rainCount; i++) {
        final x = inner.left + rainRng.nextDouble() * inner.width;
        final stagger = rainRng.nextDouble() * .42;
        final fall = (rainProgress * 1.35 - stagger).clamp(0.0, 1.0).toDouble();
        final y = inner.top - 22 + fall * (inner.height + 44);
        final color = colors[(rainStartIndex + i) % colors.length];
        final w = math.max(3.0, size.width * .012).toDouble();
        final h = w * 1.65;
        final paint = Paint()..color = color.withOpacity(.95);
        canvas.save();
        canvas.translate(x + tiltX * 8, y);
        canvas.rotate(rainProgress * 5 + i * .31);
        canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: w, height: h), paint);
        canvas.restore();
      }
    }
    canvas.restore();
    final shine = Paint()..color = const Color(0x44FFFFFF)..strokeWidth = 3..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(size.width * .075, 28), Offset(size.width * .075, size.height * .55), shine);
  }

  @override
  bool shouldRepaint(covariant _PetalJarPainter oldDelegate) => true;
}
