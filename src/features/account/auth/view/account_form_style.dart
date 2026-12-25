import 'package:material_ui/material_ui.dart';

const accountBlue = Color(0xff426bc5);
Color accountCanvas(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xff141b29)
    : const Color(0xffeaf1ff);

class AccountFormTheme extends StatelessWidget {
  const AccountFormTheme({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final panel = dark ? const Color(0xff222b3c) : Colors.white;
    final link = dark ? const Color(0xffb5d1ff) : const Color(0xff335caa);
    final fill = dark ? const Color(0xff303c52) : const Color(0xfff2f5fa);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide.none,
    );
    return Theme(
      data: theme.copyWith(
        scaffoldBackgroundColor: accountCanvas(context),
        appBarTheme: theme.appBarTheme.copyWith(
          backgroundColor: accountCanvas(context),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        cardTheme: theme.cardTheme.copyWith(
          color: panel,
          margin: EdgeInsets.zero,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
          ),
        ),
        inputDecorationTheme: theme.inputDecorationTheme.copyWith(
          filled: true,
          fillColor: fill,
          border: border,
          enabledBorder: border,
          disabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: accountBlue, width: 1.4),
          ),
          errorBorder: border.copyWith(
            borderSide: BorderSide(color: theme.colorScheme.error),
          ),
          focusedErrorBorder: border.copyWith(
            borderSide: BorderSide(color: theme.colorScheme.error, width: 1.4),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 16,
          ),
          helperMaxLines: 3,
          errorMaxLines: 4,
          labelStyle: theme.textTheme.bodyMedium?.copyWith(
            color: dark ? const Color(0xffc1cbe0) : const Color(0xff606f89),
          ),
        ),
        chipTheme: theme.chipTheme.copyWith(
          backgroundColor: fill,
          selectedColor: dark
              ? const Color(0xff394e77)
              : const Color(0xffdae6ff),
          showCheckmark: false,
          side: BorderSide.none,
          shape: const StadiumBorder(),
        ),
        checkboxTheme: theme.checkboxTheme.copyWith(
          fillColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? accountBlue : null,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: accountBlue,
            shape: const StadiumBorder(),
            elevation: 0,
            minimumSize: const Size(48, 52),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            textStyle: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: link,
            backgroundColor: fill,
            side: BorderSide.none,
            shape: const StadiumBorder(),
            minimumSize: const Size(48, 48),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: link),
        ),
      ),
      child: child,
    );
  }
}

class AccountFormScaffold extends StatelessWidget {
  const AccountFormScaffold({super.key, this.appBar, required this.body});
  final PreferredSizeWidget? appBar;
  final Widget body;
  @override
  Widget build(BuildContext context) => AccountFormTheme(
    child: Scaffold(
      appBar: appBar,
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: body,
        ),
      ),
    ),
  );
}

class AccountFormCard extends StatelessWidget {
  const AccountFormCard({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final narrow =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.textScalerOf(context).scale(16) > 20;
    return Card(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: narrow ? 12 : 20,
          vertical: 20,
        ),
        child: child,
      ),
    );
  }
}

enum AccountField {
  phone(Icons.phone_iphone_rounded, accountBlue),
  email(Icons.alternate_email_rounded, accountBlue),
  person(Icons.person_outline_rounded, accountBlue),
  code(Icons.shield_outlined, Color(0xff318978)),
  password(Icons.lock_outline_rounded, Color(0xff8566bd)),
  identity(Icons.badge_outlined, Color(0xff8566bd));

  const AccountField(this.icon, this.color);
  final IconData icon;
  final Color color;
  Widget? leading(BuildContext context) {
    // Preserve the full text width for long labels and six-digit codes.
    if (MediaQuery.textScalerOf(context).scale(16) > 20) return null;
    return Icon(
      icon,
      size: 21,
      color: Theme.of(context).brightness == Brightness.dark
          ? Color.lerp(color, Colors.white, .36)
          : color,
    );
  }
}
