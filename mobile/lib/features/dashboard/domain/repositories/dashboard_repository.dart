import '../../data/models/health_model.dart'; 
abstract class DashboardRepository { 
Future<HealthModel> getBackendHealth(); 
}