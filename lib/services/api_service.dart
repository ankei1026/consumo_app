// lib/services/api_service.dart
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  // static const String baseUrl = 'http://consumo-cagwait.online/api';
  // static const String baseHost = 'consumo-cagwait.online';
  static const String baseHost = '127.0.0.1:8000';

  // Cache for resolved IP
  static String? _cachedIp;
  static DateTime? _ipCacheTime;
  static const Duration _ipCacheDuration = Duration(minutes: 30);

  final storage = const FlutterSecureStorage();

  // Helper method to resolve hostname to IP with caching
  Future<String?> _resolveHostname() async {
    // Return cached IP if still valid
    if (_cachedIp != null && _ipCacheTime != null) {
      if (DateTime.now().difference(_ipCacheTime!) < _ipCacheDuration) {
        print('Using cached IP: $_cachedIp');
        return _cachedIp;
      }
    }

    try {
      print('Resolving hostname: $baseHost');
      final addresses = await InternetAddress.lookup(baseHost);
      if (addresses.isNotEmpty) {
        _cachedIp = addresses.first.address;
        _ipCacheTime = DateTime.now();
        print('Resolved IP: $_cachedIp');
        return _cachedIp;
      }
    } catch (e) {
      print('DNS lookup failed: $e');
    }
    return null;
  }

  // Get base URL with optional IP fallback
  Future<String> _getBaseUrl() async {
    // If we have a cached IP and it's valid, use it
    if (_cachedIp != null && _ipCacheTime != null) {
      if (DateTime.now().difference(_ipCacheTime!) < _ipCacheDuration) {
        return 'http://$_cachedIp/api';
      }
    }

    // Try to resolve hostname
    final ip = await _resolveHostname();
    if (ip != null) {
      return 'http://$ip/api';
    }

    // Fallback to original domain
    return baseUrl;
  }

  // Enhanced HTTP request with retry and fallback
  Future<http.Response> _makeRequest(
    Future<http.Response> Function(String url) requestBuilder, {
    int maxRetries = 2,
  }) async {
    Exception lastError = Exception('Unknown error');

    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        String url = baseUrl;

        // On retry attempts, try using IP if available
        if (attempt > 0) {
          final ip = await _resolveHostname();
          if (ip != null) {
            url = 'http://$ip/api';
            print('Retry attempt $attempt using IP: $url');
          } else {
            print('Retry attempt $attempt using domain: $url');
          }
        } else {
          print('Attempt $attempt using domain: $url');
        }

        final response = await requestBuilder(url).timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw TimeoutException('Request timeout after 30 seconds');
          },
        );

        return response;
      } on SocketException catch (e) {
        lastError = e;
        print('Socket error on attempt $attempt: $e');
        if (attempt == maxRetries) rethrow;
        await Future.delayed(Duration(seconds: 2 * (attempt + 1)));
      } on http.ClientException catch (e) {
        lastError = e;
        print('Client error on attempt $attempt: $e');
        if (attempt == maxRetries) rethrow;
        await Future.delayed(Duration(seconds: 2 * (attempt + 1)));
      } catch (e) {
        print('Error on attempt $attempt: $e');
        if (attempt == maxRetries) rethrow;
        await Future.delayed(Duration(seconds: 2 * (attempt + 1)));
      }
    }

    throw lastError;
  }

  // Helper for GET requests with authentication
  Future<http.Response> _authenticatedGet(String endpoint) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Not authenticated');
    }

    return await _makeRequest((url) async {
      return await http.get(
        Uri.parse('$url$endpoint'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Host': baseHost,
        },
      );
    });
  }

  // Helper for POST requests with authentication
  Future<http.Response> _authenticatedPost(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Not authenticated');
    }

    return await _makeRequest((url) async {
      return await http.post(
        Uri.parse('$url$endpoint'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Host': baseHost,
        },
        body: json.encode(body),
      );
    });
  }

  // Helper for PUT requests with authentication
  Future<http.Response> _authenticatedPut(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Not authenticated');
    }

    return await _makeRequest((url) async {
      return await http.put(
        Uri.parse('$url$endpoint'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Host': baseHost,
        },
        body: json.encode(body),
      );
    });
  }

  // Helper for DELETE requests with authentication
  Future<http.Response> _authenticatedDelete(String endpoint) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Not authenticated');
    }

    return await _makeRequest((url) async {
      return await http.delete(
        Uri.parse('$url$endpoint'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Host': baseHost,
        },
      );
    });
  }

  // Helper for multipart requests with authentication
  Future<http.StreamedResponse> _authenticatedMultipart(
    String endpoint,
    Map<String, String> fields,
    String? imagePath,
  ) async {
    final token = await getToken();

    if (token == null) {
      throw Exception('Not authenticated');
    }

    final ip = await _resolveHostname();
    final url = ip != null ? 'http://$ip/api$endpoint' : '$baseUrl$endpoint';

    var request = http.MultipartRequest('POST', Uri.parse(url));

    request.headers['Authorization'] = 'Bearer $token';
    request.headers['Accept'] = 'application/json';
    request.headers['Host'] = baseHost;

    // Add fields
    request.fields.addAll(fields);

    // Add image if provided
    if (imagePath != null && imagePath.isNotEmpty) {
      var imageFile = await http.MultipartFile.fromPath('image', imagePath);
      request.files.add(imageFile);
      print('Image file added: ${imageFile.filename}');
    }

    return await request.send();
  }

  // Get token from secure storage
  Future<String?> getToken() async {
    return await storage.read(key: 'auth_token');
  }

  // Get stored consumer data
  Future<Map<String, String?>> getStoredConsumer() async {
    return {
      'custcode': await storage.read(key: 'custcode'),
      'name': await storage.read(key: 'consumer_name'),
      'account_number': await storage.read(key: 'account_number'),
      'meter_number': await storage.read(key: 'meter_number'),
      'mobile_number': await storage.read(key: 'mobile_number'),
      'address': await storage.read(key: 'address'),
      'connection_type': await storage.read(key: 'connection_type'),
    };
  }

  // Login method using meter number and account number
  Future<Map<String, dynamic>> login({
    required String meterNumber,
    required String accountNumber,
  }) async {
    try {
      print('=== FLUTTER REQUEST ===');
      print('URL: ${Uri.parse('$baseUrl/consumer/login')}');
      print(
        'Body: ${jsonEncode({'meter_number': meterNumber, 'account_number': accountNumber})}',
      );

      print(
        'Attempting login with meter: $meterNumber, account: $accountNumber',
      );

      final response = await _makeRequest((url) async {
        return await http.post(
          Uri.parse('$url/consumer/login'),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'Host': baseHost,
          },
          body: json.encode({
            'meter_number': meterNumber,
            'account_number': accountNumber,
            'device_name': 'flutter_${DateTime.now().millisecondsSinceEpoch}',
          }),
        );
      });

      print('Login response status: ${response.statusCode}');
      print('Login response body: ${response.body}');

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success']) {
        final consumer = data['data']['consumer'];

        // Save token securely
        await storage.write(key: 'auth_token', value: data['data']['token']);
        await storage.write(key: 'custcode', value: consumer['custcode']);
        await storage.write(key: 'consumer_name', value: consumer['name']);
        await storage.write(
          key: 'account_number',
          value: consumer['account_number'],
        );
        await storage.write(
          key: 'meter_number',
          value: consumer['meter_number'],
        );
        await storage.write(
          key: 'mobile_number',
          value: consumer['mobile_number'] ?? '',
        );
        await storage.write(key: 'address', value: consumer['address'] ?? '');
        await storage.write(
          key: 'connection_type',
          value: consumer['connection_type'],
        );

        return consumer;
      } else {
        throw Exception(data['message'] ?? 'Login failed');
      }
    } on SocketException catch (e) {
      print('Socket error during login: $e');
      throw Exception(
        'Network error: Cannot connect to server. Please check your internet connection and try again.',
      );
    } on TimeoutException catch (e) {
      print('Timeout during login: $e');
      throw Exception(
        'Connection timeout: Server is taking too long to respond. Please try again.',
      );
    } catch (e) {
      print('Login error: $e');
      throw Exception('Login Error: $e');
    }
  }

  // Update consumer profile (address and mobile number only)
  Future<Map<String, dynamic>> updateProfile({
    required String? mobileNumber,
    required String? address,
  }) async {
    try {
      final token = await getToken();

      if (token == null) {
        throw Exception('Not authenticated');
      }

      Map<String, dynamic> data = {};
      if (mobileNumber != null && mobileNumber.isNotEmpty) {
        data['mobile_number'] = mobileNumber;
      }
      if (address != null && address.isNotEmpty) {
        data['address'] = address;
      }

      final response = await _authenticatedPut('/consumer/profile', data);

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData['success']) {
        // Update stored data
        if (mobileNumber != null) {
          await storage.write(key: 'mobile_number', value: mobileNumber);
        }
        if (address != null) {
          await storage.write(key: 'address', value: address);
        }

        return responseData['data']['consumer'];
      } else {
        throw Exception(responseData['message'] ?? 'Update failed');
      }
    } catch (e) {
      print('Update error: $e');
      throw Exception('Connection error: $e');
    }
  }

  // Get advisories
  Future<List<dynamic>> getAdvisories() async {
    try {
      print('Fetching advisories...');

      final response = await _authenticatedGet('/consumer/advisories');

      print('Advisories response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Advisories fetched: ${data['data']?.length ?? 0}');
        return data['data'] ?? [];
      } else if (response.statusCode == 401) {
        await storage.delete(key: 'auth_token');
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception('Failed to load advisories: ${response.statusCode}');
      }
    } catch (e) {
      print('Get advisories error: $e');
      throw Exception('Connection error: $e');
    }
  }

  // Get dashboard data
  Future<Map<String, dynamic>> getDashboard() async {
    try {
      print('Fetching dashboard data...');

      final response = await _authenticatedGet('/consumer/dashboard');

      print('Dashboard response status: ${response.statusCode}');
      print('Dashboard response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['data'];
        } else {
          throw Exception(data['message'] ?? 'Failed to load dashboard data');
        }
      } else if (response.statusCode == 401) {
        await storage.delete(key: 'auth_token');
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception(
          'Failed to load dashboard data: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Get dashboard error: $e');
      rethrow;
    }
  }

  // Get water consumptions
  Future<Map<String, dynamic>> getWaterConsumptions({int page = 1}) async {
    try {
      print('Fetching water consumptions...');

      final response = await _authenticatedGet(
        '/consumer/water-consumptions?page=$page',
      );

      print('Water consumptions response status: ${response.statusCode}');
      print('Water consumptions response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data;
        } else {
          throw Exception(
            data['message'] ?? 'Failed to load water consumptions',
          );
        }
      } else if (response.statusCode == 401) {
        await storage.delete(key: 'auth_token');
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception(
          'Failed to load water consumptions: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Get water consumptions error: $e');
      rethrow;
    }
  }

  // Get consumption statistics
  Future<Map<String, dynamic>> getConsumptionStats({int? year}) async {
    try {
      String endpoint = '/consumer/water-consumptions/statistics';
      if (year != null) {
        endpoint += '?year=$year';
      }

      print('Fetching consumption stats from: $endpoint');

      final response = await _authenticatedGet(endpoint);

      print('Consumption stats response status: ${response.statusCode}');
      print('Consumption stats response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data;
        } else {
          throw Exception(
            data['message'] ?? 'Failed to load consumption statistics',
          );
        }
      } else if (response.statusCode == 401) {
        await storage.delete(key: 'auth_token');
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception(
          'Failed to load consumption statistics: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Get consumption stats error: $e');
      rethrow;
    }
  }

  // Get consumption trends
  Future<Map<String, dynamic>> getConsumptionTrends() async {
    try {
      print('Fetching consumption trends...');

      final response = await _authenticatedGet(
        '/consumer/water-consumptions/trends',
      );

      print('Consumption trends response status: ${response.statusCode}');
      print('Consumption trends response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data;
        } else {
          throw Exception(
            data['message'] ?? 'Failed to load consumption trends',
          );
        }
      } else if (response.statusCode == 401) {
        await storage.delete(key: 'auth_token');
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception(
          'Failed to load consumption trends: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Get consumption trends error: $e');
      rethrow;
    }
  }

  // Get auth headers for API calls
  Future<Map<String, String>> getAuthHeaders() async {
    final token = await getToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  // Logout
  Future<void> logout() async {
    final token = await getToken();

    if (token != null) {
      try {
        await _makeRequest((url) async {
          return await http.post(
            Uri.parse('$url/consumer/logout'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Host': baseHost,
            },
          );
        });
      } catch (e) {
        print('Logout error: $e');
      }
    }

    // Clear all stored data
    await storage.deleteAll();
  }

  // ============= REPORT METHODS =============

  // Submit a new report
  Future<Map<String, dynamic>> submitReport({
    required int waterConsumptionId,
    required String content,
    String? imagePath,
  }) async {
    try {
      print('=== Submitting Report ===');
      print('Water Consumption ID: $waterConsumptionId');
      print('Content: $content');
      print('Image Path: $imagePath');

      final streamedResponse = await _authenticatedMultipart(
        '/consumer/reports',
        {
          'water_consumption_id': waterConsumptionId.toString(),
          'content': content,
        },
        imagePath,
      );

      var responseBody = await streamedResponse.stream.bytesToString();

      print('Response Status Code: ${streamedResponse.statusCode}');
      print('Response Body: $responseBody');

      final data = json.decode(responseBody);

      if (streamedResponse.statusCode == 201 && data['success']) {
        return data;
      } else if (streamedResponse.statusCode == 401) {
        await storage.delete(key: 'auth_token');
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception(data['message'] ?? 'Failed to submit report');
      }
    } catch (e) {
      print('Submit report error: $e');
      rethrow;
    }
  }

  // Get all reports
  Future<Map<String, dynamic>> getReports({int page = 1}) async {
    try {
      print('Fetching reports...');

      final response = await _authenticatedGet('/consumer/reports?page=$page');

      print('Reports response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data;
        } else {
          throw Exception(data['message'] ?? 'Failed to load reports');
        }
      } else if (response.statusCode == 401) {
        await storage.delete(key: 'auth_token');
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception('Failed to load reports: ${response.statusCode}');
      }
    } catch (e) {
      print('Get reports error: $e');
      rethrow;
    }
  }

  // Get report analysis
  Future<Map<String, dynamic>> getReportAnalysis(int reportId) async {
    try {
      print('Fetching report analysis for ID: $reportId');

      final response = await _authenticatedGet(
        '/consumer/reports/$reportId/analysis',
      );

      print('Report analysis response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else if (response.statusCode == 401) {
        await storage.delete(key: 'auth_token');
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception(
          'Failed to load report analysis: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Get report analysis error: $e');
      rethrow;
    }
  }

  // Get single report
  Future<Map<String, dynamic>> getReport(int reportId) async {
    try {
      final response = await _authenticatedGet('/consumer/reports/$reportId');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else if (response.statusCode == 401) {
        await storage.delete(key: 'auth_token');
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception('Failed to load report: ${response.statusCode}');
      }
    } catch (e) {
      print('Get report error: $e');
      rethrow;
    }
  }

  // Delete report
  Future<void> deleteReport(int reportId) async {
    try {
      final response = await _authenticatedDelete(
        '/consumer/reports/$reportId',
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (!data['success']) {
          throw Exception(data['message'] ?? 'Failed to delete report');
        }
      } else if (response.statusCode == 401) {
        await storage.delete(key: 'auth_token');
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception('Failed to delete report: ${response.statusCode}');
      }
    } catch (e) {
      print('Delete report error: $e');
      rethrow;
    }
  }

  // ============= SUPPORT TICKET METHODS =============

  // Submit support ticket
  Future<Map<String, dynamic>> submitSupportTicket({
    required String subject,
    required String message,
    String? imagePath,
  }) async {
    try {
      print('=== Submitting Support Ticket ===');
      print('Subject: $subject');
      print('Message: $message');
      print('Image Path: $imagePath');

      final streamedResponse = await _authenticatedMultipart(
        '/consumer/support-tickets',
        {'subject': subject, 'message': message},
        imagePath,
      );

      var responseBody = await streamedResponse.stream.bytesToString();

      print('Response Status Code: ${streamedResponse.statusCode}');
      print('Response Body: $responseBody');

      final data = json.decode(responseBody);

      if (streamedResponse.statusCode == 201 && data['success']) {
        return data;
      } else if (streamedResponse.statusCode == 401) {
        await storage.delete(key: 'auth_token');
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception(data['message'] ?? 'Failed to submit support ticket');
      }
    } catch (e) {
      print('Submit support ticket error: $e');
      rethrow;
    }
  }

  // Get all support tickets
  Future<Map<String, dynamic>> getSupportTickets({int page = 1}) async {
    try {
      print('Fetching support tickets...');

      final response = await _authenticatedGet(
        '/consumer/support-tickets?page=$page',
      );

      print('Support tickets response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else if (response.statusCode == 401) {
        await storage.delete(key: 'auth_token');
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception(
          'Failed to load support tickets: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Get support tickets error: $e');
      rethrow;
    }
  }

  // Get single support ticket
  Future<Map<String, dynamic>> getSupportTicket(int ticketId) async {
    try {
      final response = await _authenticatedGet(
        '/consumer/support-tickets/$ticketId',
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else if (response.statusCode == 401) {
        await storage.delete(key: 'auth_token');
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception(
          'Failed to load support ticket: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Get support ticket error: $e');
      rethrow;
    }
  }

  // Update support ticket (add response)
  Future<Map<String, dynamic>> updateSupportTicket(
    int ticketId, {
    String? status,
  }) async {
    try {
      Map<String, dynamic> data = {};
      if (status != null) {
        data['status'] = status;
      }

      final response = await _authenticatedPut(
        '/consumer/support-tickets/$ticketId',
        data,
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData['success']) {
        return responseData;
      } else if (response.statusCode == 401) {
        await storage.delete(key: 'auth_token');
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception(responseData['message'] ?? 'Failed to update ticket');
      }
    } catch (e) {
      print('Update support ticket error: $e');
      rethrow;
    }
  }

  // Delete support ticket
  Future<void> deleteSupportTicket(int ticketId) async {
    try {
      final response = await _authenticatedDelete(
        '/consumer/support-tickets/$ticketId',
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (!data['success']) {
          throw Exception(data['message'] ?? 'Failed to delete ticket');
        }
      } else if (response.statusCode == 401) {
        await storage.delete(key: 'auth_token');
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception('Failed to delete ticket: ${response.statusCode}');
      }
    } catch (e) {
      print('Delete support ticket error: $e');
      rethrow;
    }
  }

  /// Get a single support ticket by ID
  Future<Map<String, dynamic>> getSupportTicketDetail(int ticketId) async {
    try {
      print('Fetching support ticket detail for ID: $ticketId');

      final response = await _authenticatedGet(
        '/consumer/support-tickets/$ticketId',
      );

      print('Support ticket detail response status: ${response.statusCode}');
      print('Support ticket detail response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data;
        } else {
          throw Exception(data['message'] ?? 'Failed to load support ticket');
        }
      } else if (response.statusCode == 401) {
        await storage.delete(key: 'auth_token');
        throw Exception('Session expired. Please login again.');
      } else if (response.statusCode == 404) {
        throw Exception('Support ticket not found');
      } else {
        throw Exception(
          'Failed to load support ticket: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Get support ticket detail error: $e');
      rethrow;
    }
  }
}
