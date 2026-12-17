import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:installments/core/platform/native_share.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(MethodChannelNativeShare.channelName);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('envia método e argumentos que o Kotlin e o Swift esperam', () async {
    MethodCall? received;
    messenger.setMockMethodCallHandler(channel, (call) async {
      received = call;
      return true;
    });

    final opened = await MethodChannelNativeShare().shareText(
      'texto',
      subject: 'assunto',
    );

    expect(opened, isTrue);
    expect(received?.method, 'shareText');
    expect(received?.arguments, {'text': 'texto', 'subject': 'assunto'});
  });

  test('sem assunto, a chave nem vai', () async {
    MethodCall? received;
    messenger.setMockMethodCallHandler(channel, (call) async {
      received = call;
      return true;
    });
    await MethodChannelNativeShare().shareText('texto');
    expect(received?.arguments, {'text': 'texto'});
  });

  test('nativo devolvendo false ou null vira false', () async {
    messenger.setMockMethodCallHandler(channel, (_) async => false);
    expect(await MethodChannelNativeShare().shareText('t'), isFalse);
    messenger.setMockMethodCallHandler(channel, (_) async => null);
    expect(await MethodChannelNativeShare().shareText('t'), isFalse);
  });

  test('PlatformException vira false', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'invalid_args'),
    );
    expect(await MethodChannelNativeShare().shareText('t'), isFalse);
  });

  test('plataforma sem implementação vira false', () async {
    expect(await MethodChannelNativeShare().shareText('t'), isFalse);
  });
}
