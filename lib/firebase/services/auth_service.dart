import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class AuthService {
  final firebase.FirebaseAuth _auth = firebase.FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _supabase = supabase.Supabase.instance.client;

  firebase.User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// Registrar usuario en Firebase Authentication y guardar en Firestore
  Future<String?> registerUser({
    required String name,
    required String email,
    required String password,
    required String userLevel,
  }) async {
    try {
      // Crear usuario en Firebase Authentication
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      // Enviar verificación de correo
      await userCredential.user!.sendEmailVerification();

      // Obtener el UID del usuario creado
      String uid = userCredential.user!.uid;

      // Crear objeto de usuario para Firestore
      Map<String, dynamic> userData = {
        "uid": uid,
        "name": name,
        "email": email,
        "userLevel": userLevel,
        "isFirstTime": true,
        "hasCompletedTest": false,
        "createdAt": DateTime.now().toIso8601String(),
        "updatedAt": DateTime.now().toIso8601String(),
      };

      // Guardar en Firestore (colección 'users', documento con UID)
      await _db.collection("users").doc(uid).set(userData);

      return null; // Éxito
    } catch (e) {
      return e.toString(); // Retornar error si ocurre
    }
  }

  /// Iniciar sesión solo si el correo está verificado
  Future<String?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      // First check if email exists
      bool emailExists = await isEmailRegistered(email);
      if (!emailExists) {
        return "El correo electrónico no está registrado en el sistema.";
      }

      // Attempt sign in
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (!credential.user!.emailVerified) {
        await _auth.signOut();
        return "Debes verificar tu correo antes de iniciar sesión.";
      }

      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return "No existe una cuenta con este correo electrónico.";
        case 'invalid-credential':
        case 'wrong-password':
          return "La contraseña ingresada no es correcta.";
        case 'invalid-email':
          return "El formato del correo electrónico no es válido.";
        case 'user-disabled':
          return "Esta cuenta ha sido deshabilitada.";
        case 'too-many-requests':
          return "Demasiados intentos fallidos. Por favor, intenta más tarde.";
        default:
          return "Error al iniciar sesión: ${e.message}";
      }
    } catch (e) {
      return "Error inesperado al iniciar sesión.";
    }
  }

  /// Verificar si el usuario ya ha completado el test
  Future<bool> hasUserCompletedTest(String uid) async {
    try {
      DocumentSnapshot userDoc = await _db.collection("users").doc(uid).get();
      if (userDoc.exists) {
        return userDoc['hasCompletedTest'] ?? false;
      }
      return false;
    } catch (e) {
      print("Error al verificar test completado: $e");
      return false;
    }
  }

  /// Guardar el nivel del usuario en Firestore tras completar el test
  Future<void> updateUserLevel(String uid, String level) async {
    try {
      await _db.collection("users").doc(uid).update({
        "userLevel": level,
        "hasCompletedTest": true,
        "updatedAt": DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print("Error al actualizar nivel del usuario: $e");
    }
  }

  Future<List<Map<String, dynamic>>> getRanking() async {
    try {
      QuerySnapshot<Map<String, dynamic>> rankingSnapshot =
          await _db
              .collection("test_results")
              .orderBy("score", descending: true)
              .orderBy("timestamp", descending: false)
              .limit(10)
              .get();

      List<Map<String, dynamic>> ranking = [];

      for (var doc in rankingSnapshot.docs) {
        Map<String, dynamic> data = doc.data();

        // Obtener el nombre desde "users" en caso de ser necesario
        String uid = doc.id;
        DocumentSnapshot<Map<String, dynamic>> userDoc =
            await _db.collection("users").doc(uid).get();

        if (userDoc.exists && userDoc.data()?["name"] != null) {
          data["name"] = userDoc.data()?["name"];
        }

        ranking.add(data);
      }

      return ranking;
    } catch (e) {
      print("Error al obtener ranking: $e");
      return [];
    }
  }

  Future<Map<String, dynamic>?> getUserProgress() async {
    User? user = _auth.currentUser;
    if (user != null) {
      DocumentSnapshot<Map<String, dynamic>> userDoc =
          await _db.collection("test_results").doc(user.uid).get();
      return userDoc.data();
    }
    return null;
  }

  /// Obtener usuario actual

  /// Obtener datos del usuario desde Firestore
  Future<Map<String, dynamic>?> getUserData() async {
    User? user = _auth.currentUser;
    if (user != null) {
      DocumentSnapshot<Map<String, dynamic>> userDoc =
          await _db.collection("users").doc(user.uid).get();
      return userDoc.data();
    }
    return null;
  }

  /// Subir imagen de perfil a Firebase Storage y obtener la URL
  Future<String?> uploadProfileImage(File imageFile) async {
    try {
      // Check file size
      if (await imageFile.length() > 2 * 1024 * 1024) {
        throw Exception('La imagen es demasiado grande. Máximo 2MB permitido.');
      }

      final user = _auth.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      // Get current user data to check if they have an existing profile picture
      DocumentSnapshot<Map<String, dynamic>> userDoc =
          await _db.collection("users").doc(user.uid).get();
      String? currentAvatarUrl = userDoc.data()?['avatarUrl'];

      // If there's an existing image, delete it from Supabase
      if (currentAvatarUrl != null) {
        try {
          final oldFilePath =
              currentAvatarUrl.split('profile-pictures/').last.split('?').first;
          await _supabase.storage.from('profile-pictures').remove([
            'profile-pictures/$oldFilePath',
          ]);
        } catch (e) {
          print("Error deleting old image: $e");
          // Continue with upload even if delete fails
        }
      }

      // Upload new image
      final fileName =
          '${user.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = 'profile-pictures/$fileName';

      await _supabase.storage
          .from('profile-pictures')
          .upload(
            filePath,
            imageFile,
            fileOptions: supabase.FileOptions(
              contentType: 'image/jpeg',
              upsert: true,
            ),
          );

      final imageUrl =
          '${_supabase.storage.from('profile-pictures').getPublicUrl(filePath)}?t=${DateTime.now().millisecondsSinceEpoch}';
      return imageUrl;
    } on supabase.StorageException catch (e) {
      throw Exception('Error de Supabase: ${e.message}');
    } catch (e) {
      throw Exception('Error al subir la imagen: ${e.toString()}');
    }
  }

  /// Actualizar datos del usuario (nombre, imagen de perfil)
  Future<void> updateUserProfile({
    required String name,
    String? imageUrl,
  }) async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return;

      Map<String, dynamic> updateData = {
        "name": name,
        "updatedAt": DateTime.now().toIso8601String(),
      };

      if (imageUrl != null) {
        updateData["avatarUrl"] = imageUrl;
      }

      // Actualizar el nombre en la colección "users"
      await _db.collection("users").doc(user.uid).update(updateData);

      // También actualizar en la colección "test_results"
      DocumentSnapshot testDoc =
          await _db.collection("test_results").doc(user.uid).get();

      if (testDoc.exists) {
        await _db.collection("test_results").doc(user.uid).update({
          "name": name,
        });
        print("✅ Nombre actualizado en test_results");
      }

      print("✅ Datos actualizados en users y test_results");
    } catch (e) {
      print("❌ Error al actualizar Firestore: $e");
    }
  }

  /// Cambiar la contraseña del usuario
  Future<String?> updateUserPassword(String newPassword) async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return "Usuario no autenticado";

      await user.updatePassword(newPassword);
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  /// Cerrar sesión
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// Reenviar correo de verificación
  Future<String?> sendVerificationEmail() async {
    try {
      User? user = _auth.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
        return null; // Éxito
      }
      return "El usuario ya ha verificado su correo o no está autenticado.";
    } catch (e) {
      return e.toString();
    }
  }

  /// Verifica si el correo está registrado en Firebase Authentication
  Future<bool> isEmailRegistered(String email) async {
    try {
      String trimmedEmail =
          email
              .trim()
              .toLowerCase(); // Convertir a minúsculas y quitar espacios

      // Buscar en Firestore
      var userQuery =
          await _db
              .collection("users")
              .where("email", isEqualTo: trimmedEmail)
              .get();

      if (userQuery.docs.isNotEmpty) {
        return true; // Si existe en Firestore, está registrado
      }

      // Si no está en Firestore, verificar en Firebase Authentication
      var signInMethods = await _auth.fetchSignInMethodsForEmail(trimmedEmail);
      return signInMethods.isNotEmpty;
    } catch (e) {
      print("Error al verificar correo: $e");
      return false;
    }
  }

  Future<String?> resetPassword({required String email}) async {
    bool exists = await isEmailRegistered(email);
    if (!exists) {
      return "El correo no está registrado en el sistema.";
    }

    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null; // Éxito
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> verifyAndChangePassword(
    String currentPassword,
    String newPassword,
  ) async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return "Usuario no autenticado";

      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      // Reautenticamos al usuario antes de cambiar la contraseña
      await user.reauthenticateWithCredential(credential);

      // Si la autenticación es exitosa, cambiamos la contraseña
      await user.updatePassword(newPassword);
      return null; // Éxito
    } catch (e) {
      return "Error contraseña actual no es la correcta";
    }
  }

  /// Verificar si el usuario puede realizar un nuevo desafío
  Future<bool> canUserTakeChallenge() async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return false;

      DocumentSnapshot<Map<String, dynamic>> userDoc =
          await _db.collection("users").doc(user.uid).get();

      if (!userDoc.exists) return true;

      Map<String, dynamic>? userData = userDoc.data();
      String? lastChallengeDate = userData?['lastChallengeDate'];

      if (lastChallengeDate == null) return true;

      DateTime lastChallenge = DateTime.parse(lastChallengeDate);
      DateTime now = DateTime.now();

      Duration difference = now.difference(lastChallenge);
      return difference.inHours >= 24;
    } catch (e) {
      print("Error verificando disponibilidad del desafío: $e");
      return false;
    }
  }

  /// Registrar la finalización de un desafío
  Future<void> recordChallengeCompletion({
    required int score,
    required int totalQuestions,
  }) async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return;

      await _db.collection("users").doc(user.uid).update({
        'lastChallengeDate': DateTime.now().toIso8601String(),
        'lastChallengeScore': score,
        'totalChallengesCompleted': FieldValue.increment(1),
      });

      // Registrar en historial de desafíos
      await _db
          .collection("users")
          .doc(user.uid)
          .collection("challengeHistory")
          .add({
            'date': DateTime.now().toIso8601String(),
            'score': score,
            'totalQuestions': totalQuestions,
          });
    } catch (e) {
      print("Error registrando completación del desafío: $e");
    }
  }

  /// Obtener tiempo restante para próximo desafío
  Future<Duration?> getTimeUntilNextChallenge() async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return null;

      DocumentSnapshot<Map<String, dynamic>> userDoc =
          await _db.collection("users").doc(user.uid).get();

      if (!userDoc.exists) return Duration.zero;

      Map<String, dynamic>? userData = userDoc.data();
      String? lastChallengeDate = userData?['lastChallengeDate'];

      if (lastChallengeDate == null) return Duration.zero;

      DateTime lastChallenge = DateTime.parse(lastChallengeDate);
      DateTime nextAvailable = lastChallenge.add(const Duration(hours: 24));
      DateTime now = DateTime.now();

      if (now.isAfter(nextAvailable)) return Duration.zero;
      return nextAvailable.difference(now);
    } catch (e) {
      print("Error obteniendo tiempo restante: $e");
      return null;
    }
  }
}
