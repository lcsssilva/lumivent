import 'profiles_strings.dart';

class ProfilesStringsPt extends ProfilesStrings {
  const ProfilesStringsPt();

  @override
  String get savedTitle => 'Perfis salvos';
  @override
  String get intro =>
      'Um perfil guarda juntas as curvas dos ventiladores e as configurações '
      'de iluminação. Aplicar um perfil nunca altera sua montagem física: '
      'ventiladores por porta, ligação do hub, nomes e tamanhos dos grupos e '
      'a posição de cada dispositivo no canvas.';
  @override
  String count(int count, int max) => '$count de $max perfis';
  @override
  String get saveCurrent => 'Salvar configurações atuais…';
  @override
  String get matchesCurrent => 'Igual às configurações atuais';
  @override
  String savedOn(String date) => 'Salvo em $date';
  @override
  String get emptyTitle => 'Nenhum perfil ainda';
  @override
  String get emptyBody =>
      'Ajuste os ventiladores e a iluminação do seu jeito e escolha “Salvar '
      'configurações atuais…” para guardá-los como um perfil que você pode '
      'aplicar depois. Alertas, idioma e tema não fazem parte do perfil.';
  @override
  String get apply => 'Aplicar';
  @override
  String get update => 'Atualizar com as configurações atuais';
  @override
  String get rename => 'Renomear';
  @override
  String get delete => 'Excluir';
  @override
  String applyTooltip(String name) => 'Aplicar “$name”';
  @override
  String updateTooltip(String name) =>
      'Atualizar “$name” com as configurações atuais';
  @override
  String renameTooltip(String name) => 'Renomear “$name”';
  @override
  String deleteTooltip(String name) => 'Excluir “$name”';
  @override
  String get saveDialogTitle => 'Salvar configurações atuais';
  @override
  String get renameDialogTitle => 'Renomear perfil';
  @override
  String get nameLabel => 'Nome do perfil';
  @override
  String nameCounter(int length, int max) => '$length / $max';
  @override
  String applyTitle(String name) => 'Aplicar “$name”?';
  @override
  String get applyBody => 'Isto vai alterar:';
  @override
  String get applyChangesFans =>
      'Ventiladores: curvas, fonte de temperatura e resposta de cada grupo.';
  @override
  String get applyChangesLighting =>
      'Iluminação: efeito e seus valores, brilho, modos de hardware, modo e '
      'cor de cada dispositivo e as chaves de ARGB e de suspensão.';
  @override
  String get applyKeeps =>
      'Sua montagem física continua como está: ventiladores por porta, '
      'ligação do hub, nomes e tamanhos dos grupos e posições dos '
      'dispositivos no canvas.';
  @override
  String updateTitle(String name) => 'Atualizar “$name”?';
  @override
  String get updateBody =>
      'O perfil passará a guardar as configurações atuais de ventiladores e '
      'iluminação no lugar do que guarda agora. As configurações atuais não '
      'mudam.';
  @override
  String deleteTitle(String name) => 'Excluir “$name”?';
  @override
  String get deleteBody =>
      'O perfil será removido. As configurações atuais não mudam.';
  @override
  String saved(String name) => 'Perfil “$name” salvo.';
  @override
  String applied(String name) => 'Perfil “$name” aplicado.';
  @override
  String get nameEmpty => 'Digite um nome.';
  @override
  String nameTooLong(int max) => 'Use no máximo $max caracteres.';
  @override
  String get nameDuplicate => 'Outro perfil já tem este nome.';
  @override
  String limitReached(int max) =>
      'O limite de $max perfis foi atingido. Exclua um para salvar outro.';
  @override
  String appliedWithDefaultEffect(String name) =>
      'Perfil "$name" aplicado. O efeito dele não está mais instalado, então o efeito padrão está em uso.';
}
