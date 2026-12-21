import 'alerts_strings.dart';

class AlertsStringsPt extends AlertsStrings {
  const AlertsStringsPt();

  @override
  String get cpuTemperatureTitle => 'Temperatura da CPU alta';
  @override
  String get gpuTemperatureTitle => 'Temperatura do hotspot da GPU alta';
  @override
  String get ssdTemperatureTitle => 'Temperatura do SSD alta';
  @override
  String get pumpStoppedTitle => 'Bomba parada';
  @override
  String get fanStoppedTitle => 'Grupo de ventoinhas parado';
  @override
  String get gpuFanStoppedTitle => 'Ventoinha da GPU parada com calor';
  @override
  String get fanFailsafeTitle => 'Grupo de ventoinhas em velocidade segura';
  @override
  String get ssdHealthCautionTitle => 'Saúde do SSD: atenção';
  @override
  String get ssdHealthBadTitle => 'Saúde do SSD: ruim';
  @override
  String get ssdCriticalWarningTitle => 'Aviso crítico do SSD';
  @override
  String get deviceLostTitle => 'Dispositivo perdido';
  @override
  String get telemetryStalledTitle => 'Leituras dos sensores paradas';
  @override
  String cpuTemperatureDetail(String value, String limit) =>
      'A CPU está em $value (limite $limit).';
  @override
  String gpuTemperatureDetail(String value, String limit) =>
      'O hotspot da GPU está em $value (limite $limit).';
  @override
  String ssdTemperatureDetail(String name, String value, String limit) =>
      '$name está em $value (limite $limit).';
  @override
  String get pumpStoppedDetail =>
      'A bomba do AIO marca 0 rpm depois de estar girando.';
  @override
  String fanStoppedDetail(String group) =>
      '$group marca 0 rpm enquanto o controle de ventoinhas o aciona.';
  @override
  String get gpuFanStoppedDetail =>
      'A ventoinha da GPU marca 0 rpm com o hotspot quente.';
  @override
  String fanFailsafeDetail(String group) =>
      '$group usa a velocidade segura porque a fonte de temperatura foi perdida.';
  @override
  String ssdHealthCautionDetail(String name) =>
      '$name tem 10 % ou menos de vida restante.';
  @override
  String ssdHealthBadDetail(String name) => '$name não tem mais vida restante.';
  @override
  String ssdCriticalWarningDetail(String name) =>
      '$name informa um aviso crítico NVMe.';
  @override
  String deviceLostDetail(String name) =>
      '$name estava conectado e deixou de responder.';
  @override
  String get telemetryStalledDetail =>
      'As leituras pararam de atualizar. Os outros alertas ficam em pausa até voltarem.';
  @override
  String fanGroup(int port, String? name) => name == null || name.isEmpty
      ? 'Grupo de ventoinhas $port'
      : '$name (porta $port)';
  @override
  String simulatedTitle(String title) => 'Dados simulados: $title';
  @override
  String get severityCritical => 'Crítico';
  @override
  String get severityWarning => 'Atenção';
  @override
  String get activeTitle => 'Alertas ativos';
  @override
  String get noActive => 'Nenhum alerta ativo.';
  @override
  String get historyTitle => 'Esta sessão';
  @override
  String get historyHint =>
      'Alertas que se encerraram desde que o app abriu. O histórico não é salvo.';
  @override
  String get noHistory => 'Nenhum alerta se encerrou desde que o app abriu.';
  @override
  String get offTitle => 'Alertas desativados';
  @override
  String get offNotice =>
      'Nada está sendo monitorado e nenhuma notificação é enviada. Ative os alertas nas configurações abaixo.';
  @override
  String activeSince(String time) => 'Desde $time';
  @override
  String clearedBetween(String from, String to) => '$from até $to';
  @override
  String get open => 'Abrir';
  @override
  String activeCount(int count) =>
      count == 1 ? '1 alerta ativo' : '$count alertas ativos';
  @override
  String get settingsTitle => 'Configurações de alertas';
  @override
  String get enabled => 'Alertas';
  @override
  String get enabledHint =>
      'Monitorar temperaturas, ventoinhas, dispositivos e SSDs.';
  @override
  String get notifications => 'Notificações da área de trabalho';
  @override
  String get notificationsHint =>
      'Mostra uma notificação quando um alerta começa, mesmo com a janela oculta.';
  @override
  String get cpuLimit => 'Limite de temperatura da CPU';
  @override
  String get gpuLimit => 'Limite do hotspot da GPU';
  @override
  String get ssdLimit => 'Limite de temperatura do SSD';
  @override
  String get limitHint =>
      'Alerta quando a leitura fica no limite ou acima dele por 30 segundos.';
  @override
  String get raiseLimit => 'Aumentar limite';
  @override
  String get lowerLimit => 'Diminuir limite';
  @override
  String get fanAlerts => 'Alertas de ventoinhas e bomba';
  @override
  String get fanAlertsHint =>
      'Bomba ou ventoinha parada, ventoinha da GPU parada com calor, velocidade segura.';
  @override
  String get deviceAlerts => 'Alertas de dispositivos';
  @override
  String get deviceAlertsHint =>
      'Um dispositivo conectado é perdido ou as leituras dos sensores param.';
  @override
  String get ssdHealthAlerts => 'Alertas de saúde do SSD';
  @override
  String get ssdHealthAlertsHint =>
      'Saúde em atenção ou ruim, e avisos críticos NVMe.';
  @override
  String get dashboardTitle => 'Alertas';
  @override
  String get dashboardNone => 'Nenhum alerta ativo';
  @override
  String get dashboardOff => 'Alertas desativados';
  @override
  String dashboardMore(int count) => '+$count';
}
