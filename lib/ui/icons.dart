import 'package:flutter/material.dart';

/// Icon data type used by the app (Material rounded icon family).
typedef AppIconData = IconData;

/// Semantic icon set used everywhere in the app.
///
/// The app is always RTL, so directional icons are fixed for right-to-left.
/// Note: Material's [Icons.chevron_left]/[Icons.chevron_right] and
/// [Icons.arrow_back] carry `matchTextDirection: true`, so [Icon] mirrors them
/// automatically in RTL — never hand-flip them here:
///  * [chevronForward] = chevron_right (renders pointing LEFT in RTL) → next
///  * [chevronBack]    = chevron_left  (renders pointing RIGHT in RTL) → prev
///  * [back]           = arrow_back    (renders pointing RIGHT in RTL)
/// Diagonal compass icons ([north_east] etc.) are NOT mirrored by Flutter, so
/// the RTL-correct diagonals are chosen explicitly below.
class Hi {
  Hi._();

  // ---- navigation / chrome ------------------------------------------------
  static const AppIconData home = Icons.home_rounded;
  static const AppIconData calendar = Icons.calendar_month_rounded;
  static const AppIconData users = Icons.people_alt_rounded;
  static const AppIconData grid = Icons.grid_view_rounded;
  static const AppIconData add = Icons.add_rounded;
  static const AppIconData close = Icons.close_rounded;
  static const AppIconData search = Icons.search_rounded;
  static const AppIconData back = Icons.arrow_back_rounded;
  // Material chevrons self-mirror in RTL: chevron_right renders "‹" (points
  // left = forward), chevron_left renders "›" (points right = back).
  static const AppIconData chevronForward = Icons.chevron_right_rounded;
  static const AppIconData chevronBack = Icons.chevron_left_rounded;
  static const AppIconData chevronDown = Icons.keyboard_arrow_down_rounded;
  static const AppIconData arrowUp = Icons.arrow_upward_rounded;
  static const AppIconData arrowDown = Icons.arrow_downward_rounded;
  // Diagonals are not auto-mirrored: in RTL "up + forward" is up-left (↖) and
  // "down + backward" is down-right (↘).
  static const AppIconData arrowUpRight = Icons.north_west_rounded;
  static const AppIconData arrowDownLeft = Icons.south_east_rounded;
  static const AppIconData externalLink = Icons.open_in_new_rounded;

  // ---- people -------------------------------------------------------------
  static const AppIconData user = Icons.person_outline_rounded;
  static const AppIconData userAdd = Icons.person_add_alt_1_rounded;
  static const AppIconData userCheck = Icons.how_to_reg_rounded;

  // ---- salon / services ---------------------------------------------------
  static const AppIconData scissors = Icons.content_cut_rounded;
  static const AppIconData services = Icons.design_services_rounded;
  static const AppIconData palette = Icons.palette_outlined;
  static const AppIconData hand = Icons.back_hand_outlined;
  static const AppIconData flower = Icons.spa_outlined;
  static const AppIconData sparkles = Icons.auto_awesome_outlined;
  static const AppIconData droplet = Icons.water_drop_outlined;
  static const AppIconData store = Icons.storefront_rounded;

  // ---- agenda / time ------------------------------------------------------
  static const AppIconData clock = Icons.schedule_rounded;
  static const AppIconData calendarToday = Icons.today_rounded;
  static const AppIconData calendarCheck = Icons.event_available_rounded;
  static const AppIconData calendarRemove = Icons.event_busy_rounded;
  static const AppIconData note = Icons.event_note_rounded;
  static const AppIconData stickyNote = Icons.sticky_note_2_outlined;
  static const AppIconData alarm = Icons.alarm_rounded;
  static const AppIconData alarmOff = Icons.alarm_off_rounded;
  static const AppIconData bell = Icons.notifications_none_rounded;
  static const AppIconData bellRing = Icons.notifications_active_outlined;
  static const AppIconData notification = Icons.notifications_none_rounded;
  static const AppIconData notificationActive = Icons.notifications_active_outlined;
  static const AppIconData sun = Icons.wb_sunny_outlined;
  static const AppIconData moon = Icons.nightlight_outlined;

  // ---- finance ------------------------------------------------------------
  static const AppIconData wallet = Icons.account_balance_wallet_outlined;
  static const AppIconData receipt = Icons.receipt_long_rounded;
  static const AppIconData shoppingBag = Icons.shopping_bag_outlined;
  static const AppIconData package = Icons.inventory_2_outlined;
  static const AppIconData tag = Icons.sell_outlined;
  static const AppIconData trendingUp = Icons.trending_up_rounded;
  static const AppIconData trendingDown = Icons.trending_down_rounded;

  // ---- gallery / media ----------------------------------------------------
  static const AppIconData image = Icons.photo_library_outlined;
  static const AppIconData imageAdd = Icons.add_photo_alternate_outlined;
  static const AppIconData imageOff = Icons.image_not_supported_outlined;
  static const AppIconData camera = Icons.photo_camera_outlined;
  static const AppIconData upload = Icons.upload_rounded;

  // ---- account / system ---------------------------------------------------
  static const AppIconData mail = Icons.alternate_email_rounded;
  static const AppIconData login = Icons.login_rounded;
  static const AppIconData logout = Icons.logout_rounded;
  static const AppIconData lock = Icons.lock_outline_rounded;
  static const AppIconData settings = Icons.settings_outlined;
  static const AppIconData shield = Icons.shield_outlined;
  static const AppIconData shieldCheck = Icons.verified_user_outlined;
  static const AppIconData cloudBackup = Icons.backup_outlined;
  static const AppIconData cloudCheck = Icons.cloud_done_outlined;
  static const AppIconData restore = Icons.restore_rounded;
  static const AppIconData history = Icons.history_rounded;
  static const AppIconData info = Icons.info_outline_rounded;
  static const AppIconData help = Icons.help_outline_rounded;
  static const AppIconData alert = Icons.warning_amber_rounded;
  static const AppIconData alertCircle = Icons.error_outline_rounded;
  static const AppIconData tick = Icons.check_rounded;
  static const AppIconData checkCircle = Icons.check_circle_outline_rounded;
  static const AppIconData delete = Icons.delete_outline_rounded;
  static const AppIconData heart = Icons.favorite_border_rounded;
  static const AppIconData playCircle = Icons.play_circle_outline_rounded;
  static const AppIconData edit = Icons.edit_outlined;
  static const AppIconData sound = Icons.music_note_rounded;
  static const AppIconData instagram = Icons.camera_alt_rounded;
}

/// App-wide icon widget: crisp, consistently sized rounded icons.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = 18,
    this.color,
    this.strokeWidth = 1.7,
    this.mirror = false,
  });

  final AppIconData icon;
  final double size;
  final Color? color;

  /// Kept for API compatibility with older call sites; the icon family is
  /// font-based and uses a fixed optical weight.
  final double strokeWidth;

  /// Mirror horizontally in RTL layouts (for directional arrows only).
  final bool mirror;

  @override
  Widget build(BuildContext context) {
    // Note: directional Material icons such as [Hi.back] already carry
    // `matchTextDirection: true`, so they mirror automatically in RTL.
    return Icon(icon, size: size, color: color);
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
