import '../../../../core/constants/api_constants.dart'; 
import '../../../../core/network/api_service.dart'; 
import '../../domain/repositories/dashboard_repository.dart'; 
import '../models/health_model.dart'; 
class DashboardRepositoryImpl 
implements DashboardRepository { 
final ApiService apiService; 
DashboardRepositoryImpl({ 
required this.apiService, 
}); 
@override 
Future<HealthModel> getBackendHealth() async { 
final response = await apiService.get( 
ApiConstants.healthEndpoint, 
); 
if (response['success'] != true) { 
throw Exception( 
response['message']?.toString() ?? 
'Unable to retrieve backend health.', 
); 
} 
return HealthModel.fromJson(response); 
} 
} 