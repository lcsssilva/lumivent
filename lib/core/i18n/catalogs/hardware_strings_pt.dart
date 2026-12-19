import 'hardware_strings.dart';

class HardwareStringsPt extends HardwareStrings {
  const HardwareStringsPt();

  @override
  String get cpu => 'CPU';
  @override
  String get gpu => 'GPU';
  @override
  String get motherboard => 'Placa-mãe';
  @override
  String get memory => 'Memória';
  @override
  String get storage => 'Armazenamento';
  @override
  String get fanHub => 'Hub de fans';
  @override
  String get sensors => 'Sensores';
  @override
  String get sensorsWaiting => 'Aguardando';
  @override
  String get sensorsNoReading => 'Sem leitura';
  @override
  String get sensorsStale => 'Desatualizado';
  @override
  String get sensorsLive => 'Ao vivo';
  @override
  String get device => 'Dispositivo';
  @override
  String get deviceDetecting => 'Detectando…';
  @override
  String get deviceNotDetected => 'Não detectado';
  @override
  String get capabilities => 'Recursos';
  @override
  String get noCapabilities => 'Nenhum disponível';
  @override
  String capabilityUnavailable(String capability) =>
      '$capability (indisponível)';
  @override
  String get capTemperature => 'Temperatura';
  @override
  String get capFanSpeed => 'Velocidade dos fans';
  @override
  String get capUsage => 'Uso';
  @override
  String get capClock => 'Frequência';
  @override
  String get capPower => 'Consumo';
  @override
  String get capMemoryUsage => 'Uso de memória';
  @override
  String get capStorageHealth => 'Saúde do SSD (SMART)';
  @override
  String get capFanControl => 'Controle dos fans';
  @override
  String get capLighting => 'Iluminação RGB';
  @override
  String get capHardwareEffects => 'Efeitos de hardware';
  @override
  String get devices => 'Dispositivos';
  @override
  String get lightingOutputs => 'Saída de iluminação';
  @override
  String get waitingOutputStatus => 'Aguardando o estado das saídas…';
  @override
  String get outputAvailable => 'Disponível';
  @override
  String get outputUnavailable => 'Indisponível';
  @override
  String get outputUnsupported => 'Sem suporte';
  @override
  String get opensDetails => 'Abre os detalhes do componente';
  @override
  String get back => 'Voltar ao hardware';
  @override
  String get notFoundTitle => 'Componente não encontrado';
  @override
  String notFoundBody(String id) =>
      'Não existe um componente de hardware chamado "$id".';
}
