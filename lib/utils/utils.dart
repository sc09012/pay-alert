import 'package:url_launcher/url_launcher.dart';
import 'package:clipboard/clipboard.dart';

class Utils {
  static void copyToClipboard(String text) {
    FlutterClipboard.copy(text);
  }

  static void launchUrl(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }
}