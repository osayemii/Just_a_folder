import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/constants/app_colors.dart';
import '../services/auth_service.dart';
import '../services/onboarding_preferences.dart';

/// The first-run tour: three pages of copy over an illustration.
///
/// ## Why the copy lives inside the PageView
///
/// An earlier version rendered the *current* page's text and art from an
/// `_index` field, while still calling `_controller.nextPage()` on a
/// `PageController` that was never attached to anything. That throws
/// "PageController.page cannot be accessed before a PageView is built with it"
/// the moment Next is tapped - so the button was dead. Everything the page
/// shows is now built by the `PageView` itself, and `_index` is only read back
/// from it to move the dots and to know whether Next is the last call to action.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.onFinished});

  /// Called when the user finishes or skips. `finished` is true when they
  /// walked every page, false when they skipped.
  final void Function(bool finished)? onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _controller = PageController();

  /// Mirrors the PageView's position. Only ever written from
  /// `onPageChanged` - it is never the source of what is rendered, because
  /// that is what desynchronised the old version.
  int _index = 0;

  /// Set once onboarding has been recorded, so a double tap on the final button
  /// cannot record - and re-trigger - the transition twice.
  bool _recorded = false;

  static const List<OnboardingPage> _pages = [
    OnboardingPage(
      index: 0,
      title: 'Discover your fandoms',
      body: 'Deep dives, glossaries and beginner guides for every corner.',
      illustration: 'assets/onboarding/discover.svg',
    ),
    OnboardingPage(
      index: 1,
      title: 'Never miss the moment',
      body: 'Discover conventions, screenings and meetups near you.',
      illustration: 'assets/onboarding/events.svg',
    ),
    OnboardingPage(
      index: 2,
      title: 'Shop, save and ask',
      body: 'Collect what you love, keep it offline, and get a hand when stuck.',
      illustration: 'assets/onboarding/shop.svg',
    ),
  ];

  bool get _isLast => _index == _pages.length - 1;

  bool get _isFirst => _index == 0;

  @override
  void dispose() {
    // The controller is attached to the PageView, so it does need disposing -
    // but only once, and only because this State created it.
    _controller.dispose();
    super.dispose();
  }

  /// Records the outcome and leaves.
  ///
  /// Walking the whole tour marks it permanently finished in Firestore and local prefs.
  /// Skipping marks it skipped in Firestore with a timestamp and starts a 72-hour
  /// resurface timer.
  Future<void> _finish(bool finished) async {
    if (_recorded) return;
    _recorded = true;

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        if (finished) {
          await AuthService().markOnboardingCompleted(user.uid);
        } else {
          await AuthService().markOnboardingSkipped(user.uid);
        }
      }
    } catch (e) {
      debugPrint('[Onboarding] Firestore update error: $e');
    }

    if (finished) {
      await prefsMarkOnboardingCompleted();
    } else {
      await prefsMarkOnboardingSkipped();
    }

    widget.onFinished?.call(finished);

    // Navigate to main if no callback provided
    if (mounted && widget.onFinished == null) {
      Navigator.pushReplacementNamed(context, '/main');
    }
  }

  void _next() {
    _controller.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _previous() {
    _controller.previousPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _complete() => _finish(true);

  void _skip() => _finish(false);

  /// Tapping a dot jumps straight to that page.
  ///
  /// `animateToPage` rather than `jumpToPage`, because jump takes no animation
  /// and would snap. Guarded on [hasClients] - a tap can land before the first
  /// layout, and driving an unattached controller throws.
  void _jumpTo(int index) {
    if (!_controller.hasClients) return;
    if (index < 0 || index >= _pages.length) return;
    _controller.animateToPage(
      index,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            // Skip sits top-right, out of the way of the illustration.
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 12, 0),
                child: TextButton(
                  onPressed: _skip,
                  child: const Text(
                    'Skip',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ),
            ),

            // The carousel. Text and art both live in the page, so a swipe
            // moves everything together.
            //
            // One PageView, not two: a nested horizontal pager would compete
            // for the same drag gesture and the inner one would swallow the
            // swipe.
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _index = index),
                itemBuilder: (context, index) => _pages[index].build(context),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _Dots(
                count: _pages.length,
                active: _index,
                onTap: _jumpTo,
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Row(
                children: [
                  if (!_isFirst) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previous,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.border),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Previous'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: ElevatedButton(
                      // Final page completes the tour; earlier pages just advance.
                      onPressed: _isLast ? _complete : _next,
                      child: Text(_isLast ? 'Get started' : 'Next'),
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

/// A single onboarding page, as data plus its own widget.
///
/// Public because the artwork paths are worth asserting on in a test without
/// pumping a whole screen.
class OnboardingPage {
  const OnboardingPage({
    this.index = 0,
    required this.title,
    required this.body,
    required this.illustration,
  });

  final int index;
  final String title;
  final String body;

  /// Asset path for this page's illustration fallback.
  final String illustration;

  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              clipBehavior: Clip.antiAlias,
              padding: EdgeInsets.zero,
              child: StackedPhotosIllustration(
                pageIndex: index,
                fallbackSvg: illustration,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoData {
  final ImageProvider provider;
  final String fileName;
  final String fallbackAsset;

  const _PhotoData({
    required this.provider,
    required this.fileName,
    required this.fallbackAsset,
  });
}

/// Renders a dynamic stacked photo collage that completely fills the container box,
/// inspired by scattered physical prints.
/// Images are loaded from C:\bg on desktop, and from web/bg (served directly) on web.
class StackedPhotosIllustration extends StatelessWidget {
  final int pageIndex;
  final String fallbackSvg;

  const StackedPhotosIllustration({
    super.key,
    required this.pageIndex,
    required this.fallbackSvg,
  });

  List<_PhotoData> _getPhotos() {
    // 21 curated unique anime & fandom wallpapers from C:\bg with no duplicates and no Microsoft wallpapers
    const allFileNames = [
      'bg_1.png',
      'bg_2.png',
      'bg_3.jpg',
      'bg_4.png',
      'bg_5.png',
      'bg_6.jpg',
      'bg_7.png',
      'bg_8.jpg',
      'bg_9.jpg',
      'bg_10.jpg',
      'bg_11.jpg',
      'bg_12.jpg',
      'bg_13.jpg',
      'bg_14.png',
      'bg_15.webp',
      'bg_16.jpg',
      'bg_17.webp',
      'bg_18.jpg',
      'bg_19.jpg',
      'bg_20.png',
      'bg_21.jpg',
    ];

    // Exactly 7 unique non-overlapping images per page (Page 0: 0-6, Page 1: 7-13, Page 2: 14-20)
    final start = (pageIndex * 7) % allFileNames.length;
    final photos = <_PhotoData>[];

    for (var i = 0; i < 7; i++) {
      final fileName = allFileNames[(start + i) % allFileNames.length];
      ImageProvider provider;

      if (kIsWeb) {
        provider = NetworkImage('/bg/$fileName');
      } else {
        provider = AssetImage('assets/onboarding/$fileName');
      }

      photos.add(_PhotoData(
        provider: provider,
        fileName: fileName,
        fallbackAsset: 'assets/onboarding/$fileName',
      ));
    }

    return photos;
  }

  @override
  Widget build(BuildContext context) {
    final photos = _getPhotos();

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        // Card dimensions and layout arranged so that at least 6-7 images are clearly visible in the stack
        final cardConfigs = [
          // 0: Top-Left - back layer, clearly visible top and left
          _CardConfig(
            offset: Offset(-w * 0.24, -h * 0.28),
            angle: -0.14,
            width: w * 0.58,
            height: h * 0.40,
            elevation: 3,
          ),
          // 1: Top-Right - back layer, clearly visible top and right
          _CardConfig(
            offset: Offset(w * 0.24, -h * 0.28),
            angle: 0.16,
            width: w * 0.58,
            height: h * 0.40,
            elevation: 4,
          ),
          // 2: Mid-Left - middle layer, clearly visible along left edge
          _CardConfig(
            offset: Offset(-w * 0.28, 0),
            angle: 0.10,
            width: w * 0.58,
            height: h * 0.40,
            elevation: 5,
          ),
          // 3: Mid-Right - middle layer, clearly visible along right edge
          _CardConfig(
            offset: Offset(w * 0.28, 0),
            angle: -0.12,
            width: w * 0.58,
            height: h * 0.40,
            elevation: 6,
          ),
          // 4: Bottom-Left - lower layer, clearly visible at bottom-left
          _CardConfig(
            offset: Offset(-w * 0.22, h * 0.28),
            angle: -0.08,
            width: w * 0.60,
            height: h * 0.42,
            elevation: 7,
          ),
          // 5: Bottom-Right - lower layer, clearly visible at bottom-right
          _CardConfig(
            offset: Offset(w * 0.22, h * 0.28),
            angle: 0.12,
            width: w * 0.60,
            height: h * 0.42,
            elevation: 8,
          ),
          // 6: Center Focal Card - sits on top, stacked nicely without covering the surrounding cards
          _CardConfig(
            offset: const Offset(0, 0),
            angle: -0.02,
            width: w * 0.54,
            height: h * 0.36,
            elevation: 12,
          ),
        ];

        return SizedBox(
          width: w,
          height: h,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i < photos.length && i < cardConfigs.length; i++)
                _PhotoCard(
                  photo: photos[i],
                  config: cardConfigs[i],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CardConfig {
  final Offset offset;
  final double angle;
  final double width;
  final double height;
  final double elevation;

  const _CardConfig({
    required this.offset,
    required this.angle,
    required this.width,
    required this.height,
    required this.elevation,
  });
}

class _PhotoCard extends StatelessWidget {
  final _PhotoData photo;
  final _CardConfig config;

  const _PhotoCard({
    required this.photo,
    required this.config,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: config.offset,
      child: Transform.rotate(
        angle: config.angle,
        child: Container(
          width: config.width,
          height: config.height,
          padding: const EdgeInsets.fromLTRB(5, 5, 5, 14),
          decoration: BoxDecoration(
            color: const Color(0xFFFBFBFB),
            borderRadius: BorderRadius.circular(4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.48),
                blurRadius: config.elevation * 1.6,
                spreadRadius: 1,
                offset: Offset(0, config.elevation * 0.7),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: Image(
              image: photo.provider,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Image.asset(
                photo.fallbackAsset,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Image.network(
                  '/bg/${photo.fileName}',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Image.network(
                    'bg/${photo.fileName}',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF2A2348), Color(0xFF1A142E)],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.active, this.onTap});

  final int count;
  final int active;
  final void Function(int index)? onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final isActive = i == active;
        return GestureDetector(
          onTap: onTap == null ? null : () => onTap!(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            // A touch target of at least 24px, even though the dot is 6px -
            // 6px is not tappable on a phone.
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2),
            child: Container(
              height: 6,
              width: isActive ? 18 : 6,
              decoration: BoxDecoration(
                color: isActive ? AppColors.primary : AppColors.elevated,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        );
      }),
    );
  }
}
