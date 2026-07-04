import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:multi_vendor/models/confirm_signup_model.dart';
import 'package:multi_vendor/models/sign_in_model.dart';
import 'package:multi_vendor/models/sign_up_model.dart';
import 'package:multi_vendor/views/auth/confirm_sign_up_screen.dart';
import 'package:multi_vendor/views/auth/sign_in_screen.dart';
import 'package:multi_vendor/views/mainScreens/main_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController {
  Future<void> signUpUsers({
    required String email,
    required String fullName,
    required String password,
    required context,
  }) async {
    try {
      SignUpModel signUpModel = SignUpModel(
        email: email,
        fullName: fullName,
        password: password,
      );

      http.Response response = await http.post(
        Uri.parse(
          'https://3x84d3v64f.execute-api.eu-north-1.amazonaws.com/prod/create-vendor',
        ),
        body: signUpModel.toJson(),
        headers: <String, String>{
          "Content-Type": 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 201) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return ConfirmSignUpScreen(email: email);
            },
          ),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(jsonDecode(response.body)['message'])),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(jsonDecode(response.body)['details'])),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Something went wrong')));
    }
  }

  Future<void> confirmSignUp({
    required String email,
    required String code,
    required context,
  }) async {
    try {
      ConfirmSignupModel confirmSignupModel = ConfirmSignupModel(
        email: email,
        code: code,
      );
      http.Response response = await http.post(
        Uri.parse(
          'https://3x84d3v64f.execute-api.eu-north-1.amazonaws.com/prod/vendor-verify',
        ),
        body: confirmSignupModel.toJson(),
        headers: <String, String>{
          "Content-Type": 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 200) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return SignInScreen();
            },
          ),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(jsonDecode(response.body)['message'])),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(jsonDecode(response.body)['detail'])),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Something went wrong')));
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
    required context,
  }) async {
    try {
      SignInModel signInModel = SignInModel(email: email, password: password);
      http.Response response = await http.post(
        Uri.parse(
          'https://3x84d3v64f.execute-api.eu-north-1.amazonaws.com/prod/vendor-signin',
        ),
        body: signInModel.toJson(),
        headers: <String, String>{
          "Content-Type": 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('accessToken', data['accessToken']);
        await prefs.setString('idToken', data['idToken']);
        await prefs.setString('refreshToken', data['refreshToken']);
        await prefs.setBool('isLogggedIn', true);
        //Navigate user to main screen where they can buy products
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(jsonDecode(response.body)['message'])),
        );

        print('signResponse ${response.body}');
        print('saved accessToken: ${prefs.getString('accessToken')}');

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return MainScreen();
            },
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(jsonDecode(response.body)['details'])),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Something went wrong')));
    }
  }
}
