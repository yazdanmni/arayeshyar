import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

/// Icon data type used by the Hugeicons package.
typedef AppIconData = List<List<dynamic>>;

/// Semantic icon set (Hugeicons • Stroke Rounded) used everywhere in the app.
///
/// Directional icons are chosen for the app's RTL layout:
///  * [back] is a left arrow that is mirrored automatically in RTL (→ points right)
///  * [chevronForward] points to the reading-forward direction (left in RTL)
///  * [chevronBack] points to the reading-backward direction (right in RTL)
class Hi {
  Hi._();

  // ---- navigation / chrome ------------------------------------------------
  static const AppIconData home = HugeIcons.strokeRoundedHome01;
  static const AppIconData calendar = HugeIcons.strokeRoundedCalendar03;
  static const AppIconData users = HugeIcons.strokeRoundedUserMultiple;
  static const AppIconData grid = HugeIcons.strokeRoundedGrid;
  static const AppIconData add = HugeIcons.strokeRoundedAdd01;
  static const AppIconData close = HugeIcons.strokeRoundedCancel01;
  static const AppIconData search = HugeIcons.strokeRoundedSearch01;
  static const AppIconData back = HugeIcons.strokeRoundedArrowLeft01;
  static const AppIconData chevronForward = HugeIcons.strokeRoundedChevronLeft;
  static const AppIconData chevronBack = HugeIcons.strokeRoundedChevronRight;
  static const AppIconData chevronDown = HugeIcons.strokeRoundedChevronDown;
  static const AppIconData arrowUp = HugeIcons.strokeRoundedArrowUp01;
  static const AppIconData arrowDown = HugeIcons.strokeRoundedArrowDown01;
  static const AppIconData arrowUpRight = HugeIcons.strokeRoundedArrowUpRight01;
  static const AppIconData arrowDownLeft = HugeIcons.strokeRoundedArrowDownLeft01;
  static const AppIconData externalLink = HugeIcons.strokeRoundedLinkSquare01;

  // ---- people -------------------------------------------------------------
  static const AppIconData user = HugeIcons.strokeRoundedUser;
  static const AppIconData userAdd = HugeIcons.strokeRoundedUserAdd01;
  static const AppIconData userCheck = HugeIcons.strokeRoundedUserCheck01;

  // ---- salon / services ---------------------------------------------------
  static const AppIconData scissors = HugeIcons.strokeRoundedScissors;
  static const AppIconData services = HugeIcons.strokeRoundedHairDryer;
  static const AppIconData palette = HugeIcons.strokeRoundedPalette;
  static const AppIconData hand = HugeIcons.strokeRoundedHand;
  static const AppIconData flower = HugeIcons.strokeRoundedFlower;
  static const AppIconData sparkles = HugeIcons.strokeRoundedSparkles;
  static const AppIconData droplet = HugeIcons.strokeRoundedDroplet;
  static const AppIconData store = HugeIcons.strokeRoundedStore01;

  // ---- agenda / time ------------------------------------------------------
  static const AppIconData clock = HugeIcons.strokeRoundedClock01;
  static const AppIconData calendarToday = HugeIcons.strokeRoundedCalendar03;
  static const AppIconData calendarCheck = HugeIcons.strokeRoundedCalendarCheck;
  static const AppIconData calendarRemove = HugeIcons.strokeRoundedCalendarRemove01;
  static const AppIconData note = HugeIcons.strokeRoundedNote;
  static const AppIconData stickyNote = HugeIcons.strokeRoundedNote01;
  static const AppIconData alarm = HugeIcons.strokeRoundedAlarmClock;
  static const AppIconData alarmOff = HugeIcons.strokeRoundedAlarmClockOff;
  static const AppIconData bell = HugeIcons.strokeRoundedBell;
  static const AppIconData bellRing = HugeIcons.strokeRoundedBellRing;
  static const AppIconData notification = HugeIcons.strokeRoundedNotification01;
  static const AppIconData notificationActive = HugeIcons.strokeRoundedNotification02;
  static const AppIconData sun = HugeIcons.strokeRoundedSun01;
  static const AppIconData moon = HugeIcons.strokeRoundedMoon;

  // ---- finance ------------------------------------------------------------
  static const AppIconData wallet = HugeIcons.strokeRoundedWallet01;
  static const AppIconData receipt = HugeIcons.strokeRoundedReceiptText;
  static const AppIconData shoppingBag = HugeIcons.strokeRoundedShoppingBag01;
  static const AppIconData package = HugeIcons.strokeRoundedPackage01;
  static const AppIconData tag = HugeIcons.strokeRoundedTag01;
  static const AppIconData trendingUp = HugeIcons.strokeRoundedTrendingUp;
  static const AppIconData trendingDown = HugeIcons.strokeRoundedTrendingDown;

  // ---- gallery / media ----------------------------------------------------
  static const AppIconData image = HugeIcons.strokeRoundedImage01;
  static const AppIconData imageAdd = HugeIcons.strokeRoundedImageAdd01;
  static const AppIconData imageOff = HugeIcons.strokeRoundedImageNotFound01;
  static const AppIconData camera = HugeIcons.strokeRoundedCamera01;
  static const AppIconData upload = HugeIcons.strokeRoundedUpload01;

  // ---- account / system ---------------------------------------------------
  static const AppIconData mail = HugeIcons.strokeRoundedMailAtSign01;
  static const AppIconData login = HugeIcons.strokeRoundedLogin01;
  static const AppIconData logout = HugeIcons.strokeRoundedLogout01;
  static const AppIconData lock = HugeIcons.strokeRoundedLock;
  static const AppIconData settings = HugeIcons.strokeRoundedSettings01;
  static const AppIconData shield = HugeIcons.strokeRoundedShield01;
  static const AppIconData shieldCheck = HugeIcons.strokeRoundedShieldCheck;
  static const AppIconData cloudBackup = HugeIcons.strokeRoundedCloudBackup;
  static const AppIconData cloudCheck = HugeIcons.strokeRoundedCloudCheck;
  static const AppIconData restore = HugeIcons.strokeRoundedRefresh01;
  static const AppIconData history = HugeIcons.strokeRoundedHistory;
  static const AppIconData info = HugeIcons.strokeRoundedInformationCircle;
  static const AppIconData help = HugeIcons.strokeRoundedHelpCircle;
  static const AppIconData alert = HugeIcons.strokeRoundedAlert01;
  static const AppIconData alertCircle = HugeIcons.strokeRoundedAlertCircle;
  static const AppIconData tick = HugeIcons.strokeRoundedTick02;
  static const AppIconData checkCircle = HugeIcons.strokeRoundedCheckmarkCircle01;
  static const AppIconData delete = HugeIcons.strokeRoundedDelete02;
  static const AppIconData heart = HugeIcons.strokeRoundedHeart;
  static const AppIconData playCircle = HugeIcons.strokeRoundedPlayCircle;
  static const AppIconData edit = HugeIcons.strokeRoundedPencilEdit01;
  static const AppIconData sound = HugeIcons.strokeRoundedMusicNote01;
  static const AppIconData instagram = HugeIcons.strokeRoundedInstagram;
}

/// App-wide icon widget: thin, consistent stroke weight for readability.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = 20,
    this.color,
    this.strokeWidth = 1.7,
    this.mirror = false,
  });

  final AppIconData icon;
  final double size;
  final Color? color;
  final double strokeWidth;

  /// Mirror horizontally in RTL layouts (for directional arrows only).
  final bool mirror;

  @override
  Widget build(BuildContext context) {
    return HugeIcon(
      icon: icon,
      size: size,
      color: color,
      strokeWidth: strokeWidth,
      matchTextDirection: mirror,
    );
  }
}

/// The app logo (user-provided artwork) rendered as a crisp rounded tile.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 72, this.radius});

  final double size;
  final double? radius;

  static const String asset = 'assets/images/app_icon.png';

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius ?? size * 0.26),
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}
