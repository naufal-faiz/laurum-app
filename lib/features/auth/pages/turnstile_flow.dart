import 'package:flutter/material.dart';
import 'package:laurum/shared/widgets/organisms/app_bottom_sheet.dart';
import 'package:webview_flutter/webview_flutter.dart';

Future<String?> showTurnstile(BuildContext? context, String url) async {
  final page = Uri.tryParse(url);
  if (context == null ||
      page == null ||
      page.scheme != 'https' ||
      page.host.isEmpty ||
      page.userInfo.isNotEmpty) {
    return null;
  }

  BuildContext? sheetContext;
  var closed = false;
  void complete(String? token) {
    final sheet = sheetContext;
    if (closed || sheet == null || !sheet.mounted || ModalRoute.of(sheet)?.isCurrent != true) {
      return;
    }
    closed = true;
    Navigator.of(sheet).pop(token);
  }

  final controller = WebViewController();
  try {
    await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await controller.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: (request) {
          if (Uri.tryParse(request.url) == page) return NavigationDecision.navigate;
          final frame = Uri.tryParse(request.url);
          if (!request.isMainFrame &&
              ((frame?.scheme == 'https' && frame?.host == 'challenges.cloudflare.com') ||
                  request.url == 'about:blank' ||
                  request.url == 'about:srcdoc')) {
            return NavigationDecision.navigate;
          }
          return NavigationDecision.prevent;
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame == true) complete(null);
        },
      ),
    );
    await controller.addJavaScriptChannel(
      'LaurumTurnstile',
      onMessageReceived: (message) async {
        if (Uri.tryParse(await controller.currentUrl() ?? '') != page) return;
        final token = message.message;
        complete(token.isNotEmpty && token.length <= 2048 ? token : null);
      },
    );
    if (!context.mounted) return null;
    return await AppBottomSheet.show<String>(
      context: context,
      useRootNavigator: true,
      title: 'Verifikasi keamanan',
      child: Builder(
        builder: (context) {
          if (sheetContext == null) {
            sheetContext = context;
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              if (!context.mounted) return;
              try {
                await controller.loadRequest(page);
              } catch (_) {
                complete(null);
              }
            });
          }
          return SizedBox(height: 300, child: WebViewWidget(controller: controller));
        },
      ),
    );
  } catch (_) {
    return null;
  } finally {
    closed = true;
  }
}
