import 'package:jovian_divination/jovian_divination.dart';
import 'package:material_ui/material_ui.dart';

import 'guide_form.dart';

class DivinationPage extends StatelessWidget {
  const DivinationPage({
    super.key,
    this.onlineGuide,
    this.sunSign,
    this.openSynastry,
    this.openAiPermissions,
    this.active = true,
    this.returnFromHistory,
    this.onHistoryVisibilityChanged,
  });

  final OnlineGuideController? onlineGuide;
  final String? sunSign;
  final VoidCallback? openSynastry;
  final VoidCallback? openAiPermissions;
  final bool active;
  final VoidCallback? returnFromHistory;
  final ValueChanged<bool>? onHistoryVisibilityChanged;

  @override
  Widget build(BuildContext context) => GuideForm(
    key: ObjectKey(onlineGuide),
    online: onlineGuide,
    sunSign: sunSign,
    openSynastry: openSynastry,
    openAiPermissions: openAiPermissions,
    active: active,
    returnFromHistory: returnFromHistory,
    onHistoryVisibilityChanged: onHistoryVisibilityChanged,
  );
}
