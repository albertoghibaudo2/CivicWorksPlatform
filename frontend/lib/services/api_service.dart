import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/project_model.dart';
import '../models/user_model.dart';
import '../models/social_post.dart';
import '../models/budget_proposal.dart';
import '../models/milestone_model.dart';
import '../models/change_request_model.dart';

class ApiService extends ChangeNotifier {
  User? _currentUser;
  String? _token;
  List<Project> _projects = [];
  bool _isLoading = false;

  List<Project> get projects => _projects;
  bool get isLoading => _isLoading;
  User? get currentUser => _currentUser;

  static String get baseUrl => kIsWeb ? 'http://localhost:8085/api/works' : 'http://10.0.2.2:8085/api/works';

  void updateAuth(User? user, String? token) {
    debugPrint("ApiService.updateAuth: user=${user?.email}, token=${token != null ? 'Presente' : 'NULO'}");
    _currentUser = user;
    _token = token;
    if(_currentUser != null) fetchProjects();
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  Future<void> fetchProjects() async {
    debugPrint("ApiService.fetchProjects: Iniciando fetch con token=${_token != null ? 'Presente' : 'NULO'}");
    _isLoading = true;
    notifyListeners();
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: _headers,
      );
      debugPrint("ApiService.fetchProjects: Status code ${response.statusCode}");
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        _projects = data.map((json) => Project.fromJson(json)).toList();
      }
    } catch (e) { debugPrint("$e"); }
    finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String> voteProject(int projectId) async {
    return sponsorProject(projectId);
  }
  
  Future<List<Project>> fetchCompanyProjects(int companyId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/my-proposals?userId=$companyId'),
        headers: _headers,
      );
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((json) => Project.fromJson(json)).toList();
      }
    } catch (e) { debugPrint("$e"); }
    return [];
  }

  Future<List<Project>> searchProjects(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/search?query=$query'),
        headers: _headers,
      );
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((json) => Project.fromJson(json)).toList();
      }
    } catch (e) { debugPrint("$e"); }
    return [];
  }

  Future<List<Project>> geoSearch(double lat, double lon, double radius) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/geo-search?lat=$lat&lon=$lon&radius=$radius'),
        headers: _headers,
      );
      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((json) => Project.fromJson(json)).toList();
      }
    } catch (e) { debugPrint("$e"); }
    return [];
  }
  
  Future<List<SocialPost>> searchPosts(int projectId, String query) async {
      try {
        final response = await http.get(
          Uri.parse('$baseUrl/$projectId/posts/search?query=$query'),
          headers: _headers,
        );
        if(response.statusCode == 200) {
            final List data = jsonDecode(response.body);
            return data.map((e) => SocialPost.fromJson(e)).toList();
        }
      } catch(e) { debugPrint("$e"); }
      return [];
  }

  Future<String> voteBudgetProposal(int proposalId) async {
    if (_currentUser == null) return "Login requerido";
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/vote-proposal?userId=${_currentUser!.id}&proposalId=$proposalId'),
        headers: _headers,
      );
      if(res.statusCode==200) fetchProjects();
      return res.body; 
    } catch (e) { return "Error: $e"; }
  }

  Future<String> sponsorProject(int projectId, {double? amount}) async {
    if (_currentUser == null) return "Login requerido";
    try {
        final query = {
          'userId': _currentUser!.id.toString(),
          if (amount != null) 'amount': amount.toString(),
        };
        final res = await http.post(
          Uri.parse('$baseUrl/$projectId/sponsor').replace(queryParameters: query),
          headers: _headers,
        );
        if(res.statusCode==200) fetchProjects();
        return res.body;
    } catch (e) { return "Error: $e"; }
  }

  Future<List<SocialPost>> getPosts(int projectId, String channel) async {
    final res = await http.get(
      Uri.parse('$baseUrl/$projectId/posts?channel=$channel'),
      headers: _headers,
    );
    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => SocialPost.fromJson(e)).toList();
    }
    return [];
  }
  
  Future<List<BudgetProposal>> getProposalsByProject(int projectId) async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/$projectId/proposals'),
        headers: _headers,
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => BudgetProposal.fromJson(e)).toList();
      }
    } catch (e) { debugPrint("$e"); }
    return [];
  }

  Future<BudgetProposal?> getProposalDetails(int proposalId) async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/proposal/$proposalId'),
        headers: _headers,
      );
      if (res.statusCode == 200) return BudgetProposal.fromJson(jsonDecode(res.body));
    } catch(e) { debugPrint("$e"); }
    return null;
  }

  Future<String> submitProposal(BudgetProposal proposal) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/submit-proposal'),
        headers: _headers,
        body: jsonEncode(proposal.toJson()),
      );
      if (res.statusCode == 200) {
        fetchProjects();
        return "Propuesta enviada con éxito";
      }
      return "Error: ${res.body}";
    } catch (e) {
      return "Error: $e";
    }
  }

  Future<String> updateProposal(BudgetProposal proposal) async {
    if (_currentUser == null) return "Login requerido";
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/proposal/${proposal.id}?userId=${_currentUser!.id}'),
        headers: _headers,
        body: jsonEncode(proposal.toJson()),
      );
      if (res.statusCode == 200) {
        fetchProjects();
        return "Propuesta actualizada con éxito";
      }
      return "Error: ${res.body}";
    } catch (e) {
      return "Error: $e";
    }
  }

  Future<String> deleteProposal(int proposalId) async {
    if (_currentUser == null) return "Login requerido";
    try {
      final res = await http.delete(
        Uri.parse('$baseUrl/proposal/$proposalId?userId=${_currentUser!.id}'),
        headers: _headers,
      );
      if (res.statusCode == 200) {
        fetchProjects();
        return "Propuesta eliminada";
      }
      return "Error: ${res.body}";
    } catch (e) {
      return "Error: $e";
    }
  }
  
  Future<String> finishWork(int projectId) async {
     try {
       final res = await http.post(
         Uri.parse('$baseUrl/$projectId/finish?companyId=${_currentUser!.id}'),
         headers: _headers,
       );
       fetchProjects();
       return res.body;
     } catch(e) { return "Error: $e"; }
  }
  
  Future<String> validateWork(int projectId, bool positive) async {
     try {
       final res = await http.post(
         Uri.parse('$baseUrl/$projectId/validate?userId=${_currentUser!.id}&positive=$positive'),
         headers: _headers,
       );
       fetchProjects();
       return res.body;
     } catch(e) { return "Error: $e"; }
  }

  Future<String> markMilestoneComplete(int milestoneId, String evidenceUrl) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/milestones/$milestoneId/mark-complete?companyId=${_currentUser!.id}&evidenceUrl=$evidenceUrl'),
        headers: _headers,
      );
      fetchProjects();
      return res.body;
    } catch(e) { return "Error: $e"; }
  }

  Future<String> voteMilestoneValidation(int milestoneId, bool positive) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/milestones/$milestoneId/validate?userId=${_currentUser!.id}&positive=$positive'),
        headers: _headers,
      );
      fetchProjects();
      return res.body;
    } catch(e) { return "Error: $e"; }
  }

  // Updated to support rich media post structure and milestone tracking
  Future<bool> sendPost(int projectId, String content, String channel, {
    String? budgetAmount,
    String? documentUrl,
    String? audioUrl,
    String? videoUrl,
    List<String>? imageUrls,
    String? mediaType,
    int? milestoneId,
    String? parentPostId,
    double? latitude,
    double? longitude
  }) async {
    if (_currentUser == null) return false;
    final body = {
        'projectId': projectId,
        'authorId': _currentUser!.id,
        'authorName': _currentUser!.fullName,
        'content': content,
        'channel': channel,
    };
    if(budgetAmount != null) body['budgetAmount'] = budgetAmount;
    if(documentUrl != null) body['documentUrl'] = documentUrl;
    if(audioUrl != null) body['audioUrl'] = audioUrl;
    if(videoUrl != null) body['videoUrl'] = videoUrl;
    if(imageUrls != null) body['imageUrls'] = imageUrls;
    if(mediaType != null) body['mediaType'] = mediaType;
    if(milestoneId != null) body['milestoneId'] = milestoneId;
    if(parentPostId != null) body['parentPostId'] = parentPostId;
    if(latitude != null) body['latitude'] = latitude;
    if(longitude != null) body['longitude'] = longitude;
    
    final res = await http.post(
      Uri.parse('$baseUrl/$projectId/posts'),
      headers: _headers,
      body: jsonEncode(body)
    );
    if (res.statusCode >= 200 && res.statusCode < 300) {
      notifyListeners();
      return true;
    } else {
      debugPrint("Error al enviar post: ${res.statusCode} ${res.body}");
      throw Exception(res.body.isNotEmpty ? res.body : "Error ${res.statusCode}");
    }
  }
  
  // File Upload
  Future<String?> uploadFile(String filePath) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('${baseUrl.replaceAll("/works", "")}/uploads'));
      request.headers.addAll(_headers);
      request.files.add(await http.MultipartFile.fromPath('file', filePath));
      var res = await request.send();
      if(res.statusCode == 200) {
        return await res.stream.bytesToString();
      }
    } catch(e) { debugPrint("$e"); }
    return null;
  }

  Future<void> proposeProject(Map<String, dynamic> data) async {
    if (_currentUser != null) {
      data['proposerId'] = _currentUser!.id;
    }
    await http.post(
      Uri.parse('$baseUrl/propose'),
      headers: _headers,
      body: jsonEncode(data)
    );
    fetchProjects();
  }
  
  // MercadoPago Methods
  // Returns the InitPoint URL
  Future<String?> createPaymentPreference(int projectId, double amount, String type) async {
    if (_currentUser == null) return null;
    try {
      final res = await http.post(
        Uri.parse('${baseUrl.replaceAll("/works", "")}/payments/create-preference'),
        headers: _headers,
        body: jsonEncode({
          'projectId': projectId,
          'userId': _currentUser!.id,
          'amount': amount,
          'type': type
        })
      );
      if(res.statusCode == 200) return res.body; 
    } catch(e) { debugPrint("$e"); }
    return null;
  }
  
  // Mock Verification
  Future<void> verifyPaymentMock(String preferenceId) async {
      await http.post(
        Uri.parse('${baseUrl.replaceAll("/works", "")}/payments/verify-mock'),
        headers: _headers,
        body: jsonEncode({'preferenceId': preferenceId})
      );
      fetchProjects();
  }

  // Milestones
  Future<List<Milestone>> getMilestones(int projectId) async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/$projectId/milestones'),
        headers: _headers,
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => Milestone.fromJson(e)).toList();
      }
    } catch(e) { debugPrint("$e"); }
    return [];
  }

  Future<void> createMilestone(int projectId, String name, String description, int percentage, String estimatedDate) async {
    try {
      await http.post(
        Uri.parse('$baseUrl/$projectId/milestones'),
        headers: _headers,
        body: jsonEncode({
          'name': name,
          'description': description,
          'percentage': percentage,
          'estimatedCompletionDate': estimatedDate
        })
      );
      fetchProjects();
    } catch(e) { debugPrint("$e"); }
  }

  // Profile / LinkedIn
  Future<Map<String, dynamic>> getProfileData(int userId) async {
    try {
      final res = await http.get(Uri.parse('${baseUrl.replaceAll("/works", "")}/profile/$userId'), headers: _headers);
      if (res.statusCode == 200) return jsonDecode(res.body);
    } catch(e) { debugPrint("$e"); }
    return {};
  }

  Future<List<SocialPost>> getWall(int userId) async {
    try {
      final res = await http.get(Uri.parse('${baseUrl.replaceAll("/works", "")}/profile/$userId/wall'), headers: _headers);
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => SocialPost.fromJson(e)).toList();
      }
    } catch(e) { debugPrint("$e"); }
    return [];
  }

  Future<bool> sendWallPost(int userId, String content) async {
    final res = await http.post(
      Uri.parse('${baseUrl.replaceAll("/works", "")}/profile/$userId/wall/post'),
      headers: _headers,
      body: jsonEncode({ 'content': content, 'channel': 'WALL', 'authorName': _currentUser?.fullName })
    );
    if (res.statusCode >= 200 && res.statusCode < 300) {
      notifyListeners();
      return true;
    } else {
      debugPrint("Error al enviar post al muro: ${res.statusCode} ${res.body}");
      throw Exception(res.body.isNotEmpty ? res.body : "Error ${res.statusCode}");
    }
  }

  Future<void> requestEmployment(int employeeId, int employerId, String role) async {
    await http.post(
       Uri.parse('${baseUrl.replaceAll("/works", "")}/profile/employment/request?employeeId=$employeeId&employerId=$employerId&role=$role'),
       headers: _headers
    );
  }

  // Change Requests
  Future<bool> submitChangeRequest(ProjectChangeRequest req) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/${req.projectId}/change-request'),
        headers: _headers,
        body: jsonEncode(req.toJson()),
      );
      return res.statusCode == 200;
    } catch (e) { debugPrint("$e"); return false; }
  }

  Future<String> voteChangeRequest(int requestId, bool positive) async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/change-request/$requestId/vote?positive=$positive'),
        headers: _headers,
      );
      if (res.statusCode == 200) return res.body;
      return "Error al votar";
    } catch (e) { return "Error: $e"; }
  }

  Future<bool> updateProfile(int userId, Map<String, dynamic> data) async {
    try {
      final res = await http.put(
        Uri.parse('${baseUrl.replaceAll("/works", "")}/profile/$userId/edit'),
        headers: _headers,
        body: jsonEncode(data)
      );
      return res.statusCode == 200;
    } catch(e) { debugPrint("$e"); return false; }
  }

  Future<String> changePassword(int userId, String oldPassword, String newPassword) async {
    try {
      final res = await http.post(
        Uri.parse('${baseUrl.replaceAll("/works", "")}/auth/$userId/password/change?oldPassword=$oldPassword&newPassword=$newPassword'),
        headers: _headers
      );
      if(res.statusCode == 200) return res.body;
      return "Error cambiando contraseña";
    } catch(e) { return "Error: $e"; }
  }

  Future<String?> getSecurityQuestion(String email) async {
    try {
      final res = await http.get(
        Uri.parse('${baseUrl.replaceAll("/works", "")}/auth/security-question?email=$email'),
        headers: _headers
      );
      if(res.statusCode == 200) return res.body; 
    } catch(e) { debugPrint("$e"); }
    return null;
  }

  Future<String> recoverPasswordWithQuestion(String email, String answer, String newPassword) async {
    try {
      final res = await http.post(
        Uri.parse('${baseUrl.replaceAll("/works", "")}/auth/password/recover-question?email=$email&answer=$answer&newPassword=$newPassword'),
        headers: _headers
      );
      if (res.statusCode == 200) return res.body;
      return "Respuesta incorrecta";
    } catch(e) { return "Error: $e"; }
  }

  Future<Map<String, dynamic>> getProjectContext(int projectId) async {
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/$projectId/context'),
        headers: _headers,
      );
      if (res.statusCode == 200) return Map<String, dynamic>.from(jsonDecode(res.body));
    } catch (e) {
      debugPrint("ApiService.getProjectContext error: $e");
    }
    return {"population": 0, "targetVotes": 0};
  }

  Future<List<String>> getProvinces() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/demographics/provinces'), headers: _headers);
      if (res.statusCode == 200) return List<String>.from(jsonDecode(res.body));
    } catch (e) { debugPrint("$e"); }
    return [];
  }

  Future<List<Map<String, dynamic>>> getLocalities(String province) async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/demographics/localities?province=$province'), headers: _headers);
      if (res.statusCode == 200) return List<Map<String, dynamic>>.from(jsonDecode(res.body));
    } catch (e) { debugPrint("$e"); }
    return [];
  }
}
