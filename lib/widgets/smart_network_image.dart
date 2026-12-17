import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// ويدجت موحد وخفيف لعرض صور الشبكة في Travixo:
/// - يقلل استهلاك الذاكرة عبر [cacheWidth] المناسب لحجم العرض
/// - يعرض مؤشر تحميل سلس (placeholder) بدون تجميد الواجهة
/// - يتعامل مع الروابط الفارغة أو المعطوبة فوراً بخلفية متدرجة وأيقونة أنيقة
class SmartNetworkImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final int cacheWidth;
  final BorderRadius? borderRadius;
  final IconData fallbackIcon;

  const SmartNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.cacheWidth = 600,
    this.borderRadius,
    this.fallbackIcon = Icons.image_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final cleanUrl = url.trim();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget content;
    if (cleanUrl.isEmpty ||
        (!cleanUrl.startsWith('http://') && !cleanUrl.startsWith('https://'))) {
      content = _fallback(isDark);
    } else {
      content = Image.network(
        cleanUrl,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: cacheWidth,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) {
            return AnimatedOpacity(
              opacity: 1,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              child: child,
            );
          }
          return _loadingPlaceholder(isDark);
        },
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _loadingPlaceholder(isDark);
        },
        errorBuilder: (_, __, ___) => _fallback(isDark),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return content;
  }

  Widget _loadingPlaceholder(bool isDark) {
    return Container(
      width: width,
      height: height,
      color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
      alignment: Alignment.center,
      child: SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: TIColors.orangeDeep.withOpacity(0.65),
        ),
      ),
    );
  }

  Widget _fallback(bool isDark) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF1E293B), Color(0xFF0F172A)]
              : const [Color(0xFFFFF7ED), Color(0xFFFED7AA)],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        fallbackIcon,
        size: 28,
        color: isDark
            ? Colors.white.withOpacity(0.35)
            : TIColors.orangeDeep.withOpacity(0.55),
      ),
    );
  }
}
