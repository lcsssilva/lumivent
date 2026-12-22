import 'dashboard_strings.dart';

class DashboardStringsPt extends DashboardStrings {
  const DashboardStringsPt();

  @override
  String get sensors => 'Sensores';
  @override
  String get sensorsLive => 'Ao vivo';
  @override
  String get sensorsStale => 'Sem atualização';
  @override
  String get devices => 'Dispositivos';
  @override
  String get devicesNone => 'Nenhum detectado';
  @override
  String devicesAllConnected(int total) =>
      total == 1 ? '1 conectado' : '$total conectados';
  @override
  String devicesNeedAttention(int problems, int total) =>
      '$problems de $total precisam de atenção';
  @override
  String get overview => 'Visão geral';
  @override
  String get cooling => 'Refrigeração';
  @override
  String get lighting => 'Iluminação';
  @override
  String get waitingFirstReading => 'Aguardando a primeira leitura…';
  @override
  String get noReading => 'Sem leitura';
  @override
  String get pump => 'Bomba';
  @override
  String get gpuFan => 'Fan da GPU';
  @override
  String get stopped => 'Parada';
  @override
  String get safeSpeed => 'Velocidade segura';
  @override
  String dutyValue(int percent) => '$percent % de potência';
  @override
  String get noFanGroups =>
      'Nenhum grupo de fans informou a velocidade. Veja o hub em Refrigeração.';
  @override
  String get effect => 'Efeito';
  @override
  String get outputs => 'Saídas';
  @override
  String brightnessValue(int percent) => 'Brilho $percent %';
  @override
  String outputsAvailable(int available, int total) =>
      '$available de $total saídas disponíveis';
  @override
  String get noLightingOutputs => 'Nenhuma saída de iluminação informada.';
  @override
  String get waitingOutputStatus => 'Aguardando o estado das saídas…';
  @override
  String get hottest => 'Mais quente';
  @override
  String get health => 'Saúde';
  @override
  String driveCount(int count) => count == 1 ? '1 unidade' : '$count unidades';
  @override
  String get opensDetails => 'Abre os detalhes';
}
