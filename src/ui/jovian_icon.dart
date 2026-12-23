import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'glyph_style.dart';
import 'jovian_artwork.dart';

/// Keep the platform IconData and semantics for tooltips, accessibility,
/// and controls that already expose a native Icon. Only the face changes.
class JovianIcon extends Icon {
  const JovianIcon(
    super.icon, {
    super.key,
    super.size,
    super.color,
    super.shadows,
    super.semanticLabel,
    this.selected = false,
    this.outlineColor,
  });

  final bool selected;
  final Color? outlineColor;

  @override
  Widget build(BuildContext context) {
    final symbol = _symbols[icon];
    if (symbol == null) {
      return super.build(context);
    }
    final theme = IconTheme.of(context);
    final brightness = Theme.of(context).brightness;
    final dimension = size ?? theme.size ?? 24;
    // Preserve inverse, disabled and danger ink on contrasting surfaces.
    final contrast = color ?? theme.color;
    final neutral = jovianGlyphColor(brightness);
    final edge = contrast == null
        ? neutral
        : (icon == Icons.circle ||
              contrast == Theme.of(context).colorScheme.error ||
              contrast.computeLuminance() > .8 ||
              contrast.a < .75 ||
              (brightness == Brightness.dark &&
                  contrast.computeLuminance() < .14))
        ? contrast
        : Color.lerp(contrast, neutral, .76)!;
    final filled =
        selected ||
        icon == Icons.bookmark ||
        icon == Icons.push_pin ||
        icon == Icons.favorite ||
        icon == Icons.favorite_rounded ||
        icon == Icons.star_rounded ||
        icon == Icons.radio_button_checked ||
        icon == Icons.radio_button_checked_rounded ||
        icon == Icons.check ||
        icon == Icons.check_rounded;
    Widget face = _GlyphFace(
      symbol: symbol,
      filled: filled,
      edge: outlineColor ?? edge,
      brightness: brightness,
      shadows: shadows ?? theme.shadows,
    );
    if ((theme.opacity ?? 1) < 1) {
      face = Opacity(opacity: theme.opacity!, child: face);
    }
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: SizedBox.square(dimension: dimension, child: face),
      ),
    );
  }
}

// Keep buttons and scrolling in charge of the gesture. The icon only mirrors
// contact, and drops the highlight as soon as the finger starts scrolling.
class _GlyphFace extends StatefulWidget {
  const _GlyphFace({
    required this.symbol,
    required this.filled,
    required this.edge,
    required this.brightness,
    required this.shadows,
  });

  final JovianSymbol symbol;
  final bool filled;
  final Color edge;
  final Brightness brightness;
  final List<Shadow>? shadows;

  @override
  State<_GlyphFace> createState() => _GlyphFaceState();
}

class _GlyphFaceState extends State<_GlyphFace> {
  PointerDownEvent? _press;

  void _release(PointerEvent event) {
    if (_press?.pointer == event.pointer) setState(() => _press = null);
  }

  @override
  Widget build(BuildContext context) {
    final pressed = _press != null;
    Widget paint(Color edge, bool filled) => CustomPaint(
      painter: JovianArtwork(widget.symbol, filled, edge, widget.brightness),
    );
    Widget glyph = paint(widget.edge, widget.filled || pressed);
    if (widget.symbol == JovianSymbol.dot) return glyph;
    final shadows = widget.shadows;
    if (shadows != null && shadows.isNotEmpty) {
      glyph = Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          for (final shadow in shadows)
            Transform.translate(
              offset: shadow.offset,
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(
                  sigmaX: shadow.blurSigma,
                  sigmaY: shadow.blurSigma,
                ),
                child: paint(shadow.color, false),
              ),
            ),
          glyph,
        ],
      );
    }
    return Listener(
      onPointerDown: (event) {
        if (_press == null) setState(() => _press = event);
      },
      onPointerMove: (event) {
        final start = _press;
        if (start != null && (event.position - start.position).distance > 12) {
          _release(event);
        }
      },
      onPointerUp: _release,
      onPointerCancel: _release,
      child: AnimatedScale(
        scale: pressed && !MediaQuery.disableAnimationsOf(context) ? 1.12 : 1,
        duration: const Duration(milliseconds: 115),
        curve: Curves.easeOutCubic,
        child: glyph,
      ),
    );
  }
}

/// Follow the enclosing tile so programmatic expansion and restored tiles
/// use the same state as a tap, without a second controller.
class JovianExpansionIcon extends StatelessWidget {
  const JovianExpansionIcon({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ExpansibleController.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => AnimatedRotation(
        turns: controller.isExpanded ? .5 : 0,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: JovianIcon(Icons.expand_more, selected: controller.isExpanded),
      ),
    );
  }
}

final _symbols = <IconData, JovianSymbol>{
  Icons.account_balance_wallet_outlined: JovianSymbol.wallet,
  Icons.account_balance_wallet_rounded: JovianSymbol.wallet,
  Icons.account_tree_outlined: JovianSymbol.network,
  Icons.add: JovianSymbol.plus,
  Icons.add_box_outlined: JovianSymbol.plusBox,
  Icons.add_circle_outline_rounded: JovianSymbol.plusCircle,
  Icons.add_comment_outlined: JovianSymbol.write,
  Icons.add_photo_alternate_outlined: JovianSymbol.addImage,
  Icons.add_rounded: JovianSymbol.plus,
  Icons.air_rounded: JovianSymbol.wind,
  Icons.all_inclusive_rounded: JovianSymbol.link,
  Icons.alt_route_rounded: JovianSymbol.timeline,
  Icons.arrow_back: JovianSymbol.left,
  Icons.arrow_back_ios_new_rounded: JovianSymbol.prev,
  Icons.arrow_back_rounded: JovianSymbol.left,
  Icons.arrow_downward_rounded: JovianSymbol.south,
  Icons.arrow_forward_rounded: JovianSymbol.right,
  Icons.arrow_upward_rounded: JovianSymbol.north,
  Icons.article_outlined: JovianSymbol.file,
  Icons.assignment_ind_outlined: JovianSymbol.id,
  Icons.attach_file_rounded: JovianSymbol.clip,
  Icons.auto_awesome: JovianSymbol.spark,
  Icons.auto_awesome_outlined: JovianSymbol.spark,
  Icons.auto_awesome_rounded: JovianSymbol.spark,
  Icons.auto_stories_outlined: JovianSymbol.book,
  Icons.backpack_outlined: JovianSymbol.bag,
  Icons.badge_outlined: JovianSymbol.id,
  Icons.balance_rounded: JovianSymbol.law,
  Icons.bolt_outlined: JovianSymbol.bolt,
  Icons.bolt_rounded: JovianSymbol.bolt,
  Icons.bookmark: JovianSymbol.bookmark,
  Icons.bookmark_border: JovianSymbol.bookmark,
  Icons.bookmark_border_rounded: JovianSymbol.bookmark,
  Icons.brightness_5_outlined: JovianSymbol.sun,
  Icons.brightness_auto_outlined: JovianSymbol.auto,
  Icons.calendar_month_outlined: JovianSymbol.calendar,
  Icons.calendar_today_outlined: JovianSymbol.calendar,
  Icons.call: JovianSymbol.phone,
  Icons.call_end_rounded: JovianSymbol.phone,
  Icons.call_outlined: JovianSymbol.phone,
  Icons.camera_alt_outlined: JovianSymbol.photo,
  Icons.camera_rounded: JovianSymbol.photo,
  Icons.campaign_outlined: JovianSymbol.bell,
  Icons.cancel_rounded: JovianSymbol.cancel,
  Icons.chat_bubble_outline: JovianSymbol.talk,
  Icons.check: JovianSymbol.check,
  Icons.check_rounded: JovianSymbol.check,
  Icons.checklist_rounded: JovianSymbol.plan,
  Icons.checkroom_rounded: JovianSymbol.hanger,
  Icons.chevron_left_rounded: JovianSymbol.prev,
  Icons.chevron_right: JovianSymbol.next,
  Icons.chevron_right_rounded: JovianSymbol.next,
  Icons.circle: JovianSymbol.dot,
  Icons.circle_outlined: JovianSymbol.circle,
  Icons.clear_rounded: JovianSymbol.x,
  Icons.close: JovianSymbol.x,
  Icons.close_rounded: JovianSymbol.x,
  Icons.color_lens_outlined: JovianSymbol.pigment,
  Icons.compare_arrows_rounded: JovianSymbol.link,
  Icons.confirmation_number_outlined: JovianSymbol.ticket,
  Icons.copy_outlined: JovianSymbol.copy,
  Icons.copy_rounded: JovianSymbol.copy,
  Icons.currency_yen_rounded: JovianSymbol.coins,
  Icons.dark_mode_outlined: JovianSymbol.moon,
  Icons.delete_outline_rounded: JovianSymbol.trash,
  Icons.description_outlined: JovianSymbol.file,
  Icons.description_rounded: JovianSymbol.file,
  Icons.directions_walk_rounded: JovianSymbol.walking,
  Icons.diversity_3_outlined: JovianSymbol.people,
  Icons.draw_outlined: JovianSymbol.pen,
  Icons.east_rounded: JovianSymbol.right,
  Icons.eco_outlined: JovianSymbol.leaf,
  Icons.edit_outlined: JovianSymbol.pen,
  Icons.emoji_emotions_outlined: JovianSymbol.face,
  Icons.event_available_outlined: JovianSymbol.calendar,
  Icons.expand_less: JovianSymbol.up,
  Icons.expand_less_rounded: JovianSymbol.up,
  Icons.expand_more: JovianSymbol.down,
  Icons.expand_more_rounded: JovianSymbol.down,
  Icons.explore_outlined: JovianSymbol.compass,
  Icons.explore_rounded: JovianSymbol.compass,
  Icons.extension_outlined: JovianSymbol.puzzle,
  Icons.fact_check_outlined: JovianSymbol.plan,
  Icons.favorite: JovianSymbol.heart,
  Icons.favorite_border: JovianSymbol.heart,
  Icons.favorite_border_rounded: JovianSymbol.heart,
  Icons.favorite_rounded: JovianSymbol.heart,
  Icons.file_download_outlined: JovianSymbol.download,
  Icons.filter_alt_outlined: JovianSymbol.filter,
  Icons.fingerprint_rounded: JovianSymbol.finger,
  Icons.flag_outlined: JovianSymbol.flag,
  Icons.flare_rounded: JovianSymbol.spark,
  Icons.folder_outlined: JovianSymbol.folder,
  Icons.forum_outlined: JovianSymbol.talk,
  Icons.forum_rounded: JovianSymbol.talk,
  Icons.grain_rounded: JovianSymbol.stone,
  Icons.graphic_eq_rounded: JovianSymbol.wave,
  Icons.grid_view_rounded: JovianSymbol.grid,
  Icons.groups_outlined: JovianSymbol.people,
  Icons.handshake_outlined: JovianSymbol.hands,
  Icons.handshake_rounded: JovianSymbol.hands,
  Icons.hexagon_outlined: JovianSymbol.stone,
  Icons.history_rounded: JovianSymbol.history,
  Icons.home_outlined: JovianSymbol.home,
  Icons.hub_outlined: JovianSymbol.network,
  Icons.image_outlined: JovianSymbol.image,
  Icons.inbox_outlined: JovianSymbol.mail,
  Icons.info_outline: JovianSymbol.info,
  Icons.insert_drive_file_outlined: JovianSymbol.file,
  Icons.interests_outlined: JovianSymbol.grid,
  Icons.ios_share_rounded: JovianSymbol.export,
  Icons.keyboard_arrow_down_rounded: JovianSymbol.down,
  Icons.keyboard_arrow_up: JovianSymbol.up,
  Icons.keyboard_arrow_up_rounded: JovianSymbol.up,
  Icons.landscape_outlined: JovianSymbol.mountains,
  Icons.language_outlined: JovianSymbol.planet,
  Icons.light_mode_outlined: JovianSymbol.sun,
  Icons.lightbulb_outline_rounded: JovianSymbol.bulb,
  Icons.link: JovianSymbol.link,
  Icons.local_activity_outlined: JovianSymbol.ticket,
  Icons.local_fire_department_outlined: JovianSymbol.flame,
  Icons.lock_outline: JovianSymbol.lock,
  Icons.lock_outline_rounded: JovianSymbol.lock,
  Icons.manage_accounts_outlined: JovianSymbol.account,
  Icons.mark_chat_unread_outlined: JovianSymbol.mail,
  Icons.menu_book_outlined: JovianSymbol.book,
  Icons.menu_rounded: JovianSymbol.menu,
  Icons.mic_none: JovianSymbol.mic,
  Icons.mic_none_rounded: JovianSymbol.mic,
  Icons.mic_off: JovianSymbol.micOff,
  Icons.more_horiz_rounded: JovianSymbol.dots,
  Icons.music_note_rounded: JovianSymbol.music,
  Icons.nights_stay_outlined: JovianSymbol.moon,
  Icons.nights_stay_rounded: JovianSymbol.moon,
  Icons.north_east_rounded: JovianSymbol.diagonal,
  Icons.notes_rounded: JovianSymbol.file,
  Icons.ondemand_video_outlined: JovianSymbol.player,
  Icons.palette_outlined: JovianSymbol.pigment,
  Icons.palette_rounded: JovianSymbol.pigment,
  Icons.pause: JovianSymbol.pause,
  Icons.pause_rounded: JovianSymbol.pause,
  Icons.people_outline: JovianSymbol.people,
  Icons.people_outline_rounded: JovianSymbol.people,
  Icons.people_rounded: JovianSymbol.people,
  Icons.person_add_alt_1_outlined: JovianSymbol.newPerson,
  Icons.person_add_alt_outlined: JovianSymbol.newPerson,
  Icons.person_outline: JovianSymbol.person,
  Icons.person_outline_rounded: JovianSymbol.person,
  Icons.person_remove_outlined: JovianSymbol.removePerson,
  Icons.person_rounded: JovianSymbol.person,
  Icons.person_search_outlined: JovianSymbol.findPerson,
  Icons.phone_android_outlined: JovianSymbol.device,
  Icons.photo_camera_front_outlined: JovianSymbol.id,
  Icons.photo_camera_outlined: JovianSymbol.photo,
  Icons.photo_library_outlined: JovianSymbol.image,
  Icons.photo_outlined: JovianSymbol.image,
  Icons.pie_chart_outline_rounded: JovianSymbol.pie,
  Icons.place_outlined: JovianSymbol.place,
  Icons.play_arrow: JovianSymbol.play,
  Icons.play_arrow_rounded: JovianSymbol.play,
  Icons.play_circle_outline: JovianSymbol.playCircle,
  Icons.play_circle_outline_rounded: JovianSymbol.playCircle,
  Icons.privacy_tip_outlined: JovianSymbol.shield,
  Icons.public: JovianSymbol.planet,
  Icons.push_pin: JovianSymbol.pin,
  Icons.push_pin_outlined: JovianSymbol.pin,
  Icons.qr_code_2_rounded: JovianSymbol.qr,
  Icons.qr_code_scanner: JovianSymbol.scan,
  Icons.qr_code_scanner_rounded: JovianSymbol.scan,
  Icons.radar_rounded: JovianSymbol.radar,
  Icons.radio_button_checked: JovianSymbol.radio,
  Icons.radio_button_checked_rounded: JovianSymbol.radio,
  Icons.radio_button_off: JovianSymbol.circle,
  Icons.redeem_outlined: JovianSymbol.gift,
  Icons.refresh: JovianSymbol.refresh,
  Icons.refresh_rounded: JovianSymbol.refresh,
  Icons.remove_rounded: JovianSymbol.minus,
  Icons.replay_rounded: JovianSymbol.refresh,
  Icons.reply_rounded: JovianSymbol.reply,
  Icons.rss_feed_rounded: JovianSymbol.broadcast,
  Icons.savings_outlined: JovianSymbol.coins,
  Icons.scatter_plot_outlined: JovianSymbol.network,
  Icons.schedule: JovianSymbol.schedule,
  Icons.school_outlined: JovianSymbol.study,
  Icons.science_outlined: JovianSymbol.science,
  Icons.search: JovianSymbol.search,
  Icons.search_off_rounded: JovianSymbol.emptySearch,
  Icons.search_rounded: JovianSymbol.search,
  Icons.segment_rounded: JovianSymbol.segment,
  Icons.send_outlined: JovianSymbol.send,
  Icons.send_rounded: JovianSymbol.send,
  Icons.settings_outlined: JovianSymbol.gear,
  Icons.share_outlined: JovianSymbol.share,
  Icons.share_rounded: JovianSymbol.share,
  Icons.shield_outlined: JovianSymbol.shield,
  Icons.shopping_bag_outlined: JovianSymbol.bag,
  Icons.slow_motion_video_rounded: JovianSymbol.player,
  Icons.spa_outlined: JovianSymbol.leaf,
  Icons.stacked_bar_chart_rounded: JovianSymbol.bars,
  Icons.star_border_rounded: JovianSymbol.star,
  Icons.star_outline_rounded: JovianSymbol.star,
  Icons.star_rounded: JovianSymbol.star,
  Icons.stars_outlined: JovianSymbol.spark,
  Icons.sticky_note_2_outlined: JovianSymbol.file,
  Icons.stop_circle_outlined: JovianSymbol.stop,
  Icons.stop_rounded: JovianSymbol.stop,
  Icons.style_outlined: JovianSymbol.cards,
  Icons.swap_horiz_rounded: JovianSymbol.swap,
  Icons.terrain_outlined: JovianSymbol.mountains,
  Icons.timeline_rounded: JovianSymbol.timeline,
  Icons.today_outlined: JovianSymbol.calendar,
  Icons.toll_outlined: JovianSymbol.coins,
  Icons.tonality_outlined: JovianSymbol.pigment,
  Icons.touch_app_outlined: JovianSymbol.tap,
  Icons.touch_app_rounded: JovianSymbol.tap,
  Icons.track_changes_rounded: JovianSymbol.radar,
  Icons.tune_rounded: JovianSymbol.sliders,
  Icons.videocam_off_outlined: JovianSymbol.videoOff,
  Icons.videocam_outlined: JovianSymbol.video,
  Icons.view_week_outlined: JovianSymbol.week,
  Icons.visibility_off_outlined: JovianSymbol.eyeOff,
  Icons.visibility_outlined: JovianSymbol.eye,
  Icons.volume_down_outlined: JovianSymbol.sound,
  Icons.volume_up_rounded: JovianSymbol.sound,
  Icons.volunteer_activism_outlined: JovianSymbol.love,
  Icons.wallet_outlined: JovianSymbol.wallet,
  Icons.wallpaper_rounded: JovianSymbol.image,
  Icons.watch_later_outlined: JovianSymbol.schedule,
  Icons.waves_rounded: JovianSymbol.water,
  Icons.wb_sunny_outlined: JovianSymbol.sun,
  Icons.wb_twilight_outlined: JovianSymbol.horizon,
  Icons.weekend_outlined: JovianSymbol.chair,
  Icons.widgets_outlined: JovianSymbol.grid,
  Icons.work_outline_rounded: JovianSymbol.work,
  Icons.work_rounded: JovianSymbol.work,
};
