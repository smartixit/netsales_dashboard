enum SecurityBanStatus {
  active,
  lifted,
  unknown;

  static SecurityBanStatus fromActive(bool? value) => switch (value) {
    true => SecurityBanStatus.active,
    false => SecurityBanStatus.lifted,
    null => SecurityBanStatus.unknown,
  };
}
