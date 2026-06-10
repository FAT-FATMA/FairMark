// // // import 'package:firebase_auth/firebase_auth.dart';
// // // import 'package:cloud_firestore/cloud_firestore.dart';

// // // class AuthRepository {
// // //   final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
// // //   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

// // //   //  Get Current User
// // //   User? get currentUser => _firebaseAuth.currentUser;

// // //   //  LOGIN
// // //   Future<void> login({required String email, required String password}) async {
// // //     try {
// // //       await _firebaseAuth.signInWithEmailAndPassword(
// // //         email: email.trim(),
// // //         password: password.trim(),
// // //       );
// // //     } on FirebaseAuthException catch (e) {
// // //       throw _handleAuthError(e);
// // //     }
// // //   }

// // //   Future<void> register({
// // //     required String name,
// // //     required String email,
// // //     required String password,
// // //     required String role,
// // //   }) async {
// // //     try {
// // //       final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
// // //         email: email.trim(),
// // //         password: password.trim(),
// // //       );

// // //       final uid = userCredential.user!.uid;

// // //       try {
// // //         await _firestore.collection('users').doc(uid).set({
// // //           'name': name,
// // //           'email': email,
// // //           'role': role,
// // //           'createdAt': FieldValue.serverTimestamp(),
// // //         });
// // //       } catch (e) {
// // //         print("Firestore failed but auth succeeded");
// // //       }
// // //     } on FirebaseAuthException catch (e) {
// // //       throw _handleAuthError(e);
// // //     }
// // //   }

// // //   //  FORGET PASSWORD
// // //   Future<void> resetPassword(String email) async {
// // //     try {
// // //       await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
// // //     } on FirebaseAuthException catch (e) {
// // //       throw _handleAuthError(e);
// // //     }
// // //   }

// // //   //  LOGOUT
// // //   Future<void> logout() async {
// // //     await FirebaseAuth.instance.signOut();
// // //   }

// // //   //  Get User Role from Firestore
// // //   Future<String?> getUserRole() async {
// // //     final user = _firebaseAuth.currentUser;
// // //     if (user == null) return null;

// // //     final doc = await _firestore.collection('users').doc(user.uid).get();

// // //     return doc.data()?['role'];
// // //   }

// // //   //  Handle Firebase Errors
// // //   String _handleAuthError(FirebaseAuthException e) {
// // //     switch (e.code) {
// // //       case 'user-not-found':
// // //         return 'No user found with this email.';
// // //       case 'wrong-password':
// // //         return 'Incorrect password.';
// // //       case 'email-already-in-use':
// // //         return 'This email is already registered.';
// // //       case 'weak-password':
// // //         return 'Password should be at least 6 characters.';
// // //       case 'invalid-email':
// // //         return 'Invalid email format.';
// // //       case 'too-many-requests':
// // //         return 'Too many attempts. Try again later.';
// // //       default:
// // //         return 'Something went wrong. Please try again.';
// // //     }
// // //   }
// // // }
// // import 'package:dio/dio.dart';
// // import 'package:fairmark/core/network/dio_helper.dart';
// // import 'package:fairmark/core/network/token_helper.dart';

// // class AuthRepository {

// //   Future<void> login({
// //     required String email,
// //     required String password,
// //   }) async {
// //     try {
// //       final response = await DioHelper.dio.post(
// //         "/api/login",
// //         data: {
// //           "email": email,
// //           "password": password,
// //         },
// //       );

// //       final token = response.data['token'];

// //       await TokenHelper.saveToken(token);

// //     } catch (e) {
// //       throw Exception("Login failed");
// //     }
// //   }
// // }
// import 'package:dio/dio.dart';
// import 'package:fairmark/core/network/dio_helper.dart';
// import 'package:fairmark/core/network/token_helper.dart';

// // class AuthRepository {

// //   // LOGIN
// //   Future<void> login({
// //     required String email,
// //     required String password,
// //   }) async {
// //     final response = await DioHelper.dio.post(
// //       "/api/login",
// //       data: {
// //         "email": email,
// //         "password": password,
// //       },
// //     );

// //     final token = response.data['token'];
// //     await TokenHelper.saveToken(token);
// //   }

// //   // REGISTER
// //   Future<void> register({
// //     required String name,
// //     required String email,
// //     required String password,
// //     required String role,
// //   }) async {
// //     await DioHelper.dio.post(
// //       "/api/register",
// //       data: {
// //         "name": name,
// //         "email": email,
// //         "password": password,
// //         "role": role,
// //       },
// //     );
// //   }

// //   // RESET PASSWORD (لو مش عندك API سيبيه فاضي مؤقتًا)
// //   Future<void> resetPassword(String email) async {
// //     throw Exception("Not implemented yet");
// //   }

// //   // LOGOUT
// //   Future<void> logout() async {
// //     await TokenHelper.clearToken();
// //   }
// // }
// // class AuthRepository {
// //   Future<Map<String, dynamic>> login({
// //     required String email,
// //     required String password,
// //   }) async {
// //     final response = await DioHelper.dio.post(
// //       "/api/login",
// //       data: {
// //         "email": email,
// //         "password": password,
// //       },
// //     );

// //     final token = response.data['token'];
// //     final role = response.data['user']['role']; // مهم جدًا

// //     await TokenHelper.saveToken(token);
// //     await TokenHelper.saveRole(role); // هنعمله تحت

// //     return {
// //       "token": token,
// //       "role": role,
// //     };
// //   }
// // }
// class AuthRepository {
//   Future<Map<String, dynamic>> login({
//     required String email,
//     required String password,
//   }) async {
//     final response = await DioHelper.dio.post(
//       "/api/login",
//       data: {
//         "email": email,
//         "password": password,
//       },
//     );

//     final data = response.data;

//     final token = data["token"];
//     final role = data["user"]["role"];

//     await TokenHelper.saveToken(token);
//     await TokenHelper.saveRole(role);

//     return {
//       "token": token,
//       "role": role,
//     };
//   }

//   Future<String?> getUserRole() async {
//     return await TokenHelper.getRole();
//   }
// }
import 'package:dio/dio.dart';
import 'package:fairmark/core/network/dio_helper.dart';
import 'package:fairmark/core/network/token_helper.dart';

class AuthRepository {

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await DioHelper.dio.post(
        "/api/auth/login",
        data: {"email": email, "password": password},
      );

      final data = response.data;

      print("LOGIN RESPONSE => $data");

      final token = data["token"];
      final user = data["user"];

      final name = user["name"];
      final role = user["role"];

      await TokenHelper.saveToken(token);
      await TokenHelper.saveRole(role);

      print("TOKEN => $token");
      print("NAME => $name");
      print("ROLE => $role");

      return {"token": token, "user": user};
    } on DioException catch (e) {
      print(e.response?.data);

      throw Exception(e.response?.data["message"] ?? "Login failed");
    }
  }


  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final response = await DioHelper.dio.post(
      "/api/auth/register",
      data: {"name": name, "email": email, "password": password, "role": role},
    );

    print(response.statusCode);
    print(response.data);
  }

  Future<void> resetPassword(String email) async {
    await DioHelper.dio.post("/api/reset-password", data: {"email": email});
  }

  Future<void> logout() async {
    await TokenHelper.clearToken();
  }

  Future<String?> getUserRole() async {
    return await TokenHelper.getRole();
  }
}
