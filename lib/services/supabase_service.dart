import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:get/get.dart';

class SupabaseService extends GetxController {
  final SupabaseClient supabase = Supabase.instance.client;
  
  // Authentication methods
  Future<AuthResponse?> signUp(String email, String password) async {
    try {
      final response = await supabase.auth.signUp(
        email: email,
        password: password,
      );
      return response;
    } catch (e) {
      print('Error signing up: $e');
      throw Exception('Failed to sign up: $e');
    }
  }
  
  Future<AuthResponse?> signIn(String email, String password) async {
    try {
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } catch (e) {
      print('Error signing in: $e');
      throw Exception('Failed to sign in: $e');
    }
  }
  
  Future<void> signOut() async {
    try {
      await supabase.auth.signOut();
    } catch (e) {
      print('Error signing out: $e');
      throw Exception('Failed to sign out: $e');
    }
  }
  
  User? getCurrentUser() {
    return supabase.auth.currentUser;
  }
  
  Stream<AuthState> authStateChanges() {
    return supabase.auth.onAuthStateChange;
  }
  
  // Database CRUD operations
  Future<List<Map<String, dynamic>>> fetchData(String table) async {
    try {
      final response = await supabase
          .from(table)
          .select()
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching data from $table: $e');
      throw Exception('Failed to fetch data from $table: $e');
    }
  }
  
  Future<Map<String, dynamic>?> fetchById(String table, String id) async {
    try {
      final response = await supabase
          .from(table)
          .select()
          .eq('id', id)
          .single();
      return response;
    } catch (e) {
      print('Error fetching $table by id $id: $e');
      return null;
    }
  }
  
  Future<Map<String, dynamic>> insertData(String table, Map<String, dynamic> data) async {
    try {
      final response = await supabase
          .from(table)
          .insert(data)
          .select()
          .single();
      return response;
    } catch (e) {
      print('Error inserting data into $table: $e');
      throw Exception('Failed to insert data into $table: $e');
    }
  }
  
  Future<Map<String, dynamic>> updateData(String table, String id, Map<String, dynamic> data) async {
    try {
      final response = await supabase
          .from(table)
          .update(data)
          .eq('id', id)
          .select()
          .single();
      return response;
    } catch (e) {
      print('Error updating data in $table: $e');
      throw Exception('Failed to update data in $table: $e');
    }
  }
  
  Future<void> deleteData(String table, String id) async {
    try {
      await supabase
          .from(table)
          .delete()
          .eq('id', id);
    } catch (e) {
      print('Error deleting data from $table: $e');
      throw Exception('Failed to delete data from $table: $e');
    }
  }
  
  // Storage operations
  Future<String> uploadFile(String bucket, String path, File file) async {
    try {
      await supabase.storage
          .from(bucket)
          .upload(path, file);
      
      final publicUrl = supabase.storage
          .from(bucket)
          .getPublicUrl(path);
      
      return publicUrl;
    } catch (e) {
      print('Error uploading file: $e');
      throw Exception('Failed to upload file: $e');
    }
  }
  
  Future<void> deleteFile(String bucket, String path) async {
    try {
      await supabase.storage
          .from(bucket)
          .remove([path]);
    } catch (e) {
      print('Error deleting file: $e');
      throw Exception('Failed to delete file: $e');
    }
  }
  
  // Search operations
  Future<List<Map<String, dynamic>>> searchData(String table, String column, String query) async {
    try {
      final response = await supabase
          .from(table)
          .select()
          .ilike(column, '%$query%')
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error searching data in $table: $e');
      throw Exception('Failed to search data in $table: $e');
    }
  }
  
  // Filter operations
  Future<List<Map<String, dynamic>>> filterData(String table, String column, String value) async {
    try {
      final response = await supabase
          .from(table)
          .select()
          .eq(column, value)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error filtering data in $table: $e');
      throw Exception('Failed to filter data in $table: $e');
    }
  }
}