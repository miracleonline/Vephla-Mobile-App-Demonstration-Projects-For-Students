class HealthModel { 
final String application; 
final String status; 
final String message; 
HealthModel({ 
required this.application, 
required this.status, 
required this.message, 
}); 
factory HealthModel.fromJson( 
Map<String, dynamic> json, 
) { 
final data = json['data']; 
if (data is! Map<String, dynamic>) { 
throw const FormatException( 
'Invalid health response data.', 
); 
} 
return HealthModel( 
application: data['application']?.toString() ?? '', 
status: data['status']?.toString() ?? '', 
message: json['message']?.toString() ?? '', 
); 
} 
} 