import 'dart:io';

import 'package:athar_api/athar_api.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';

Future<void> main() async {
  final config = Config.fromEnvironment();
  final db = openDatabase(config.databaseUrl);
  await migrate(db);
  final api = Api(
    store: Store(db),
    google: GoogleTokenVerifier(clientIds: config.googleClientIds, keys: googleKeys()),
    sessions: Sessions(config.sessionSecret),
    adminEmails: config.adminEmails,
    contactEmail: config.contactEmail,
  );
  final server = await serve(
    const Pipeline().addMiddleware(logRequests()).addHandler(api.handler),
    InternetAddress.anyIPv4,
    config.port,
  );
  stdout.writeln('athar-api listening on ${server.port}');
}
