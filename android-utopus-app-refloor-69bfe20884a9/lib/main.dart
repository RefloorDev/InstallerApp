import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:scanbot_sdk/scanbot_sdk.dart';

import 'di/app_injector.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Existing code
  if (!kIsWeb) {
    final context = SecurityContext.defaultContext;
    context.allowLegacyUnsafeRenegotiation = true;
  }

  // Initialize Scanbot SDK
  await _initScanbotSdk();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AppInjector.instance.app,
    ),
  );
}

Future<void> _initScanbotSdk() async {
  // iOS License Key
  const iosLicenseKey = "nq5njDsttOkvOS3N0Zl+vBtiXtZoK6"
      "yUJ0r8DF0Sgz5nDjukU7pcx7O95RPG"
      "V2WPR8xz5QLHVnvlV+vQ/qtm6u0Ivj"
      "BP0T5Pxmma2sN+FBACArgMeHGrieum"
      "VAF7YcuaZsqVBHj7ynTX4n25OrqQVL"
      "WT/DfUgQFy/oh+J2krJEZP3Cd4UWQh"
      "7oNJe8do862LUpYrYDcgeC3Vr/HWiT"
      "28kvCWqfiT9SqyDgJcAerbfCtbjuhs"
      "xjcK+DnWkXpf9Wfqp84UHq36M9VDa5"
      "QqXDzMyBsoXfKxUUcWwLl6ewU4NlMo"
      "4W4Z5DTt4nLaQwFvZgZubSoyRJF2p5"
      "TCdY+UvGifUg==\nU2NhbmJvdFNESw"
      "pjb20ucmVmbG9vci5zYWxlc2FwcHxj"
      "b20ucmVmbG9vci5zYWxlc2FwcC5vY3"
      "J8Y29tLnJlZmxvb3JlLmFwcAoxODE0"
      "NzQ1NTk5CjgzODg2MDcKMQ==\n";

  // Android License Key
  const androidLicenseKey = "lXm6iYvz3O6RKRbRw7CGVnPwQQS0ka"
      "OOe985IeyrBx9z6MFowbZqGL/GgdSX"
      "v4r0SWfRuiem9J5vno+zvAYgWqkdj+"
      "pwxt30n/2ij9ZLapcyKFSmz6EVJ7Lz"
      "B6WnRau0Tt2LcrCX0b8K97FgNQDf4y"
      "AvEUwB8ciC4IVb+Jqx8Epy1Kr8P+xd"
      "DRZIg6mY2Buuwxp2+oiA9l+yCF1Lam"
      "mG9MUWQw1FDggO7hLspJ4b8XdqVshh"
      "1E1ITwth5ENfwX2Snx4KW4fTI5xRfT"
      "1DgtgxDufsDAqdPbFBzLzdo7OKC31+"
      "O3RjO1HIMU8NLSTXeaTxK1ik6TlVNX"
      "ulkx2tPeWkQg==\nU2NhbmJvdFNESw"
      "pjb20ucmVmbG9yZWluc3RhbGxlci5y"
      "ZWZsb3JlCjE4MTQ3NDU1OTkKODM4OD"
      "YwNwoy\n";

  // Automatically choose correct key
  final String licenseKey;

  if (Platform.isIOS) {
    licenseKey = iosLicenseKey;
    debugPrint("========== USING IOS LICENSE ==========");
  } else if (Platform.isAndroid) {
    licenseKey = androidLicenseKey;
    debugPrint("========== USING ANDROID LICENSE ==========");
  } else {
    throw UnsupportedError(
      'Scanbot SDK supports only Android and iOS',
    );
  }

  final config = SdkConfiguration(
    licenseKey: licenseKey,
    loggingEnabled: true,
  );

  try {
    await ScanbotSdk.initialize(config);

    debugPrint('[Scanbot] SDK initialized successfully');

    final status = await ScanbotSdk.getLicenseInfo();

    debugPrint('Platform : ${Platform.operatingSystem}');
    debugPrint('License Status : $status');
  } catch (e) {
    debugPrint('[Scanbot] SDK initialization failed: $e');
  }
}