import 'dart:io';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;

class GoogleDriveService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'https://www.googleapis.com/auth/drive.file',
    ],
  );

  Future<GoogleSignInAccount?> signIn() async {
    return await _googleSignIn.signIn();
  }

  Future<String?> uploadFile(File file) async {
    // Step 1: Sign in
    final account = await _googleSignIn.signIn();
    if (account == null) return null;

    // Step 2: Auth headers
    final authHeaders = await account.authHeaders;
    final client = _AuthenticatedClient(http.Client(), authHeaders);
    final driveApi = drive.DriveApi(client);

    // Step 3: Prepare file metadata
    final driveFile = drive.File()..name = file.uri.pathSegments.last;

    // Step 4: Upload file
    final uploadedFile = await driveApi.files.create(
      driveFile,
      uploadMedia: drive.Media(file.openRead(), file.lengthSync()),
    );

    // Step 5: Make file public (anyone with link can read)
    if (uploadedFile.id != null) {
      final permission = drive.Permission.fromJson({
        "type": "anyone",
        "role": "reader",
      });

      await driveApi.permissions.create(
        permission,
        uploadedFile.id!,
      );

      print("✅ File uploaded and made public: ${uploadedFile.id}");
    }

    // Return the Drive file ID (you can send this to backend)
    return uploadedFile.id;
  }
}

// ----------- Authenticated Client ------------
class _AuthenticatedClient extends http.BaseClient {
  final http.Client _client;
  final Map<String, String> _headers;

  _AuthenticatedClient(this._client, this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return _client.send(request..headers.addAll(_headers));
  }
}
