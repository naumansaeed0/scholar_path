// lib/services/google_drive_service.dart

import 'dart:io';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:scholar_path/models/material_model.dart';
import 'package:scholar_path/repositories/material_repository.dart';

class GoogleDriveService {
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'https://www.googleapis.com/auth/drive.file',
    ],
  );

  final MaterialRepository _materialRepo;

  // Constructor for Dependency Injection
  GoogleDriveService(this._materialRepo);

  /// Sign in user with Google
  Future<GoogleSignInAccount?> signIn() async {
    return await _googleSignIn.signIn();
  }

  /// Upload file to Google Drive and return public URL
  Future<String?> uploadFile(File file) async {
    try {
      final account = _googleSignIn.currentUser ?? await _googleSignIn.signIn();
      if (account == null) return null;

      final authHeaders = await account.authHeaders;
      final client = _AuthenticatedClient(http.Client(), authHeaders);
      final driveApi = drive.DriveApi(client);

      final driveFile = drive.File()..name = file.uri.pathSegments.last;

      final uploadedFile = await driveApi.files.create(
        driveFile,
        uploadMedia: drive.Media(file.openRead(), file.lengthSync()),
      );

      if (uploadedFile.id != null) {
        final permission = drive.Permission(type: "anyone", role: "reader");
        await driveApi.permissions.create(permission, uploadedFile.id!);

        final url = "https://drive.google.com/uc?id=${uploadedFile.id}";
        print("✅ File uploaded and public: $url");
        return url;
      }

      return null;
    } catch (e) {
      print("❌ Upload failed: $e");
      return null;
    }
  }

  /// Upload file to Google Drive AND save metadata in Firestore
  Future<MaterialModel?> uploadAndSaveMaterial(
      File file, MaterialModel material) async {
    final url = await uploadFile(file);
    if (url == null) return null;

    final updatedMaterial = material.copyWith(fileUrl: url);

    // Use the injected repository
    await _materialRepo.addMaterial(updatedMaterial);
    return updatedMaterial;
  }
}

/// ----------- Authenticated Client ------------
class _AuthenticatedClient extends http.BaseClient {
  final http.Client _client;
  final Map<String, String> _headers;

  _AuthenticatedClient(this._client, this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return _client.send(request..headers.addAll(_headers));
  }
}