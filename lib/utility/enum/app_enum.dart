enum ConnectionType { wifi, bluetooth }

int getConnectionTypeInteger(ConnectionType type) {
  switch (type) {
    case ConnectionType.bluetooth:
      return 0;
    case ConnectionType.wifi:
      return 1;
  }
}

enum TimeOfDayFormat {
  h_colon_mm_space_a,
  h_colon_mm_colon_ss_space_a,
  H_colon_mm,
  H_colon_mm_colon_ss,
  None,
}
