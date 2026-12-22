import 'common_strings.dart';

class CommonStringsPt extends CommonStrings {
  const CommonStringsPt();

  @override
  String get cancel => 'Cancelar';
  @override
  String get save => 'Salvar';
  @override
  String get remove => 'Remover';
  @override
  String get close => 'Fechar';
  @override
  String get retry => 'Tentar de novo';
  @override
  String get details => 'Detalhes';
  @override
  String get technicalDetails => 'Detalhes técnicos';
  @override
  String get none => 'Nenhum';
  @override
  String get before => 'Antes';
  @override
  String get after => 'Depois';
  @override
  String get configWriteFailed =>
      'Não foi possível salvar suas alterações. Verifique as permissões da pasta de configuração e o espaço disponível.';
  @override
  String get configNewerSchema =>
      'Sua alteração não foi salva: estes dados foram gravados por uma versão mais nova do Lumivent e foram mantidos como estavam. Atualize o app para alterá-los.';
  @override
  String configRecovered(String path) =>
      'Não foi possível ler o arquivo de configuração, então os ajustes padrão estão em uso. Uma cópia foi mantida em $path.';
  @override
  String groupName(int group) => 'Grupo $group';
}
