import 'dart:io';

import 'package:athar_api/athar_api.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';

Future<void> main() async {
  final config = Config.fromEnvironment();
  final db = openDatabase(config.databaseUrl);
  await migrate(db);
  await seedContent(db, Directory('content/adhkar'));
  final api = Api(
    store: Store(db),
    google: TokenVerifier.google(clientIds: config.googleClientIds, keys: jwksKeys(googleKeys)),
    apple: TokenVerifier.apple(clientIds: config.appleClientIds, keys: jwksKeys(appleKeys)),
    sessions: Sessions(config.sessionSecret),
    adminEmails: config.adminEmails,
    contactEmail: config.contactEmail,
    androidCertFingerprints: config.androidCertFingerprints,
    appleAppIds: config.appleAppIds,
  );
  final server = await serve(
    const Pipeline().addMiddleware(logRequests()).addHandler(api.handler),
    InternetAddress.anyIPv4,
    config.port,
  );
  stdout.writeln('athar-api listening on ${server.port}');
}
