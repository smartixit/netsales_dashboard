class PlatformTrialPolicyEntity {
  const PlatformTrialPolicyEntity({
    required this.versionNumber,
    required this.durationValue,
    required this.durationUnit,
    required this.startTrigger,
    required this.requiresManualApproval,
    required this.endBehavior,
    required this.entitlementMode,
  });

  final int versionNumber;
  final int durationValue;
  final String durationUnit;
  final String startTrigger;
  final bool requiresManualApproval;
  final String endBehavior;
  final String entitlementMode;
}
