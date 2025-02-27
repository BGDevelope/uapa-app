import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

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

      // Obtener el UID del usuario creado
      String uid = userCredential.user!.uid;

      // Crear objeto de usuario para Firestore
      Map<String, dynamic> userData = {
        "uid": uid,
        "name": name,
        "email": email,
        "userLevel": userLevel,
        "isFirstTime": true,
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

  /// Iniciar sesión con Firebase Authentication
  Future<String?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null; // Éxito
    } catch (e) {
      return e.toString(); // Retornar error si ocurre
    }
  }

  /// Obtener usuario actual
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// Cerrar sesión
  Future<void> logout() async {
    await _auth.signOut();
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
}
