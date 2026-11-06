import 'dart:convert';
import 'dart:io';
import 'package:html/parser.dart' as html;
import 'package:http/http.dart' as http;

String plainText(Object? value) => html.parse(value?.toString() ?? '').body?.text.trim() ?? '';
String? safeUrl(Object? value) {
  final uri = Uri.tryParse(value?.toString() ?? '');
  return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty ? uri.toString() : null;
}
class Apod {
  final String title, explanation, date, credit, mediaType, source;
  final String? image;
  const Apod({required this.title, required this.explanation, required this.date,
    required this.credit, required this.mediaType, required this.source, this.image});
  factory Apod.fromJson(Map<String,dynamic> j) {
    final title = plainText(j['title']);
    final source = safeUrl(j['permalink']) ?? safeUrl(j['source']) ?? safeUrl(j['url']);
    if (title.isEmpty || source == null) throw const FormatException('Niepełne dane NASA.');
    final media = j['media_type']?.toString() ?? 'image';
    return Apod(title:title, explanation:plainText(j['explanation']),
      date:plainText(j['date']), credit:plainText(j['credit'] ?? j['copyright']),
      mediaType:media, source:source,
      image:media == 'image' ? safeUrl(j['hdurl'] ?? j['image']) : null);
  }
  Map<String,dynamic> toJson() => {'title':title,'explanation':explanation,
    'date':date,'credit':credit,'media_type':mediaType,'source':source,'image':image};
}
class ApodResult {
  final Apod apod;
  final bool offline;
  const ApodResult(this.apod,{this.offline=false});
}
class ApodService {
  final http.Client client;
  final File cache;
  ApodService({required this.client, required this.cache});
  // Current NASA APOD endpoint; no API key is needed for this public feed.
  static final endpoint = Uri.https('science.nasa.gov','/wp-json/wp/v2/apod-basic',{
    'per_page':'1', '_fields':'date,title,explanation,credit,copyright,media_type,permalink,hdurl',
  });
  Future<ApodResult> load() async {
    try {
      final response = await client.get(endpoint).timeout(const Duration(seconds:15));
      if (response.statusCode != 200) throw HttpException('NASA: ${response.statusCode}');
      if (response.bodyBytes.length > 512*1024) throw const FormatException('Zbyt duża odpowiedź.');
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      final data = decoded is List && decoded.isNotEmpty ? decoded.first : decoded;
      final apod = Apod.fromJson(Map<String,dynamic>.from(data as Map));
      // A cache-write failure must not turn a successful request into an error.
      try {
        await cache.parent.create(recursive:true);
        final temp = File('${cache.path}.tmp');
        await temp.writeAsString(jsonEncode(apod.toJson()), flush:true);
        await temp.rename(cache.path);
      } catch (_) { /* Read-only storage: display the fresh content anyway. */ }
      return ApodResult(apod);
    } catch (_) {
      try {
        if (await cache.length() > 512*1024) throw const FormatException('Cache too large');
        return ApodResult(Apod.fromJson(jsonDecode(await cache.readAsString()) as Map<String,dynamic>), offline:true);
      } catch (_) { throw const HttpException('Nie udało się pobrać ciekawostki. Sprawdź internet i spróbuj ponownie.'); }
    }
  }
}
