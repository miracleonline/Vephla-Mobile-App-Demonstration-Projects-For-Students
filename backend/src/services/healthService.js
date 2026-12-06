import { getSystemHealth } from "../repositories/systemRepository.js"; 
export const getHealthStatus = () => { 
const data = getSystemHealth(); 
return { 
success: true, 
message: "TaskFlow API is running", 
data, 
}; 
}; 