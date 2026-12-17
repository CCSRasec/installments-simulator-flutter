import 'package:flutter/services.dart';

/// Abre a folha de compartilhamento do sistema com um texto.
abstract interface class NativeShare {
  /// `true` se a folha abriu. `false` quando a plataforma não tem como
  /// compartilhar; quem chama decide o plano B.
  Future<bool> shareText(String text, {String? subject});
}

final class MethodChannelNativeShare implements NativeShare {
  MethodChannelNativeShare([MethodChannel? channel])
    : _channel = channel ?? const MethodChannel(channelName);

  static const channelName = 'dev.ccsrasec.installments/share';

  final MethodChannel _channel;

  @override
  Future<bool> shareText(String text, {String? subject}) async {
    try {
      final opened = await _channel.invokeMethod<bool>('shareText', {
        'text': text,
        'subject': ?subject,
      });
      return opened ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
