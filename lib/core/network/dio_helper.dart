import 'package:dio/dio.dart';
import 'package:fairmark/core/network/api_constants.dart';
import 'package:fairmark/core/network/token_helper.dart';


class DioHelper {
  static final Dio dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl))
    ..interceptors.add(LogInterceptor(requestBody: true, responseBody: true))
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await TokenHelper.getToken();

          print("TOKEN FROM STORAGE: $token");
          print("REQUEST URL: ${options.uri}");

          
          if (token != null) {
            options.headers['Authorization'] =
                'Bearer $token'; 
          }

          return handler.next(options);
        },
      ),
    );
}
