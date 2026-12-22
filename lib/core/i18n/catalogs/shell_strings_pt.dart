import 'shell_strings.dart';

class ShellStringsPt extends ShellStrings {
  const ShellStringsPt();

  @override
  String get dashboard => 'Painel';
  @override
  String get dashboardSubtitle => 'O estado da máquina em um relance';
  @override
  String get hardware => 'Hardware';
  @override
  String get hardwareSubtitle => 'Componentes, estado e sensores';
  @override
  String get lighting => 'Iluminação';
  @override
  String get lightingSubtitle =>
      'Efeitos e cores de todos os dispositivos ARGB';
  @override
  String get cooling => 'Refrigeração';
  @override
  String get coolingSubtitle =>
      'Curvas das fans, leitura da bomba e da fan da GPU, estado do hub';
  @override
  String get explore => 'Explorar';
  @override
  String get exploreSubtitle => 'Biblioteca de efeitos';
  @override
  String get profiles => 'Perfis';
  @override
  String get profilesSubtitle =>
      'Configurações de fans e iluminação salvas, prontas para aplicar';
  @override
  String get history => 'Histórico';
  @override
  String get historySubtitle =>
      'Mínimo, média e máximo de cada sensor no período selecionado';
  @override
  String get alerts => 'Alertas';
  @override
  String get alertsSubtitle => 'Alertas ativos, histórico da sessão e limites';
  @override
  String get diagnostics => 'Diagnóstico';
  @override
  String get diagnosticsSubtitle =>
      'Backend, dispositivos, permissões e verificações do motor';
  @override
  String get settings => 'Configurações';
  @override
  String get settingsSubtitle => 'Inicialização, preferências e configuração';
  @override
  String get settingsTooltip => 'Configurações';
  @override
  String routeShortcutTooltip(String label, String keys) => '$label ($keys)';
  @override
  String get devicesHeader => 'DISPOSITIVOS';
  @override
  String get detecting => 'Detectando…';
  @override
  String get simulatedData => 'Dados simulados';
  @override
  String get simulatedDataHint =>
      'Nenhum hardware está sendo lido ou controlado. Reinicie sem '
      'LUMIVENT_BACKEND=fake para usar os dispositivos reais.';
  @override
  String get hideWindow => 'Ocultar janela';
  @override
  String get showWindow => 'Mostrar janela';
  @override
  String get turnOffAllArgb => 'Desligar todos os ARGB';
  @override
  String get quit => 'Sair';
  @override
  String get about => 'Sobre';
  @override
  String get legalese =>
      'Licença MIT · © 2026 Lucas Silva (lcsssilva)\n'
      'Projeto independente, sem afiliação com os fabricantes do hardware.';
  @override
  String get licenses => 'Licenças…';
  @override
  String get configuration => 'Configuração';
  @override
  String get exportOrImport => 'Exportar ou importar';
  @override
  String get exportOrImportDescription =>
      'Preferências, iluminação, fans, alertas e perfis num arquivo JSON. '
      'Importar '
      'aplica na hora e guarda uma cópia da configuração atual.';
  @override
  String get export => 'Exportar…';
  @override
  String get import => 'Importar…';
  @override
  String get exportDialogTitle => 'Exportar configuração';
  @override
  String get importDialogTitle => 'Importar configuração';
  @override
  String exportedTo(String path) => 'Configuração exportada para $path.';
  @override
  String importedBackupAt(String path) =>
      'Configuração importada e aplicada. A anterior ficou em $path.';
  @override
  String get importConfirmTitle => 'Importar configuração?';
  @override
  String get importConfirmBody =>
      'As preferências, a iluminação, as fans, os alertas e os perfis do '
      'arquivo substituem os atuais e valem na hora. Antes, um backup da '
      'configuração atual é salvo.';
  @override
  String get importConfirmAction => 'Substituir';
  @override
  String failed(String error) => 'Falha. Detalhes técnicos: $error';
  @override
  String get invalidJson => 'O arquivo não é um JSON válido.';
  @override
  String get notAppConfig => 'O arquivo não é uma configuração do app.';
  @override
  String get newerVersion => 'O arquivo veio de uma versão mais nova do app.';
  @override
  String get noKnownSections =>
      'O arquivo não tem preferências, iluminação, fans, alertas nem perfis.';
  @override
  String fileTooLarge(int megabytes) =>
      'O arquivo tem mais de $megabytes MB e não é uma configuração.';
  @override
  String get startupFailedTitle => 'O Lumivent não conseguiu iniciar';
  @override
  String get startupFailedHint =>
      'O erro foi escrito no terminal. Confira a configuração ou abra a pasta '
      'dela para corrigir o problema.';
  @override
  String configurationAt(String path) => 'Configuração: $path';
  @override
  String get openConfigurationFolder => 'Abrir pasta de configuração';
  @override
  String openFolderFailed(String error) =>
      'Não foi possível abrir a pasta. Detalhes técnicos: $error';
  @override
  String get engineStopped =>
      'O motor de hardware parou. As fans e a iluminação não estão mais '
      'sendo controladas: encerre o Lumivent (bandeja → Sair) e abra de novo.';
  @override
  String fanPortMoved(int from, int to) =>
      'As fans da porta $from do hub agora estão na porta $to; as '
      'configurações de iluminação e velocidade foram junto.';
  @override
  String fanPortAdded(int port) =>
      'Fans encontradas na porta $port do hub. Ajuste a quantidade e a '
      'posição em Iluminação.';
  @override
  String fanPortAmbiguous(int port) =>
      'Fans encontradas na porta $port do hub, mas mais de uma porta parou de '
      'girar: confira as configurações dela em Iluminação e Refrigeração.';
}
