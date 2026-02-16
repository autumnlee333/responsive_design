import 'package:firebase_auth/firebase_auth.dart'; 

class AuthService {
  // we keep the instance private so only the class handles auth
  // singleton
  final FirebaseAuth _auth = FirebaseAuth.instance; 

  //sign in method
  Future<User?> signIn({
    required String email,
    required String password, 
  })async{
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword
      (email: email, 
      password: password); 
      return  credential.user; 
    } on FirebaseAuthException catch(e){
      // handle specific firebase errors (upper level requirement)
      if (e.code == 'user-not-found'){
        throw Exception('No user found for that email.'); 
      } else if (e.code == 'wrong-password'){
        throw Exception('Wrong password provided.');
      } else {
        throw Exception(e.message ?? 'An unknown error occured.'); 
      } 
    } catch (e){
      throw Exception('System.error: $e'); 
    }

  }
  // sign out method
  Future<void> signOut() async{
    await _auth.signOut(); 
  }
  // Sign Up method
  Future<User?> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Update display name immediately after creation
      await credential.user?.updateDisplayName(name);
      
      return credential.user;
    } on FirebaseAuthException catch (e) {
      // We re-throw the Firebase exception so the UI can catch specific codes
      rethrow; 
    } catch (e) {
      throw Exception('System error: $e');
    }
  }
}

