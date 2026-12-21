import 'history_strings.dart';

class HistoryStringsPt extends HistoryStrings {
  const HistoryStringsPt();

  @override
  String get memoryOnlyNote =>
      'O histórico fica só na memória: até a última hora desde que o app '
      'iniciou. Nada é salvo em disco.';
  @override
  String get rangeLabel => 'Período';
  @override
  String get range5Minutes => '5 min';
  @override
  String get range15Minutes => '15 min';
  @override
  String get range1Hour => '1 h';

  @override
  String get loading => 'Aguardando o histórico…';
  @override
  String get emptyTitle => 'Ainda sem histórico';
  @override
  String get emptyBody =>
      'As leituras aparecem aqui assim que os sensores forem lidos.';

  @override
  String get current => 'Agora';
  @override
  String get minimum => 'Mín';
  @override
  String get average => 'Méd';
  @override
  String get maximum => 'Máx';
  @override
  String chartDescription(String metric, String range) =>
      '$metric nos últimos $range: faixa do mínimo ao máximo com a linha da '
      'média';

  @override
  String get cpuTctl => 'Temperatura (Tctl)';
  @override
  String get cpuCcd1 => 'Temperatura do CCD 1';
  @override
  String get clock => 'Clock';
  @override
  String get usage => 'Uso';
  @override
  String get gpuEdge => 'Temperatura da borda';
  @override
  String get gpuJunction => 'Temperatura da junção';
  @override
  String get gpuMemory => 'Temperatura da memória';
  @override
  String get gpuFan => 'Ventoinha';
  @override
  String get gpuPower => 'Consumo';
  @override
  String get videoMemoryUsed => 'Memória de vídeo em uso';
  @override
  String get memoryUsed => 'Memória em uso';
  @override
  String dimmTemperature(int slot) => 'Temperatura do módulo $slot';
  @override
  String ssdTemperature(String controller) => 'Temperatura ($controller)';
}
