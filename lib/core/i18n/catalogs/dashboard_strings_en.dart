import 'dashboard_strings.dart';

class DashboardStringsEn extends DashboardStrings {
  const DashboardStringsEn();

  @override
  String get sensors => 'Sensors';
  @override
  String get sensorsLive => 'Live';
  @override
  String get sensorsStale => 'No updates';
  @override
  String get devices => 'Devices';
  @override
  String get devicesNone => 'None detected';
  @override
  String devicesAllConnected(int total) => '$total connected';
  @override
  String devicesNeedAttention(int problems, int total) =>
      '$problems of $total need attention';
  @override
  String get overview => 'Overview';
  @override
  String get cooling => 'Cooling';
  @override
  String get lighting => 'Lighting';
  @override
  String get waitingFirstReading => 'Waiting for the first reading…';
  @override
  String get noReading => 'No reading';
  @override
  String get pump => 'Pump';
  @override
  String get gpuFan => 'GPU fan';
  @override
  String get stopped => 'Stopped';
  @override
  String get safeSpeed => 'Safe speed';
  @override
  String dutyValue(int percent) => '$percent % duty';
  @override
  String get noFanGroups =>
      'No fan group has reported a speed. Check the hub in Cooling.';
  @override
  String get effect => 'Effect';
  @override
  String get outputs => 'Outputs';
  @override
  String brightnessValue(int percent) => 'Brightness $percent %';
  @override
  String outputsAvailable(int available, int total) =>
      '$available of $total outputs available';
  @override
  String get noLightingOutputs => 'No lighting output reported.';
  @override
  String get waitingOutputStatus => 'Waiting for the output status…';
  @override
  String get hottest => 'Hottest';
  @override
  String get health => 'Health';
  @override
  String driveCount(int count) => count == 1 ? '1 drive' : '$count drives';
  @override
  String get opensDetails => 'Opens the details';
}
