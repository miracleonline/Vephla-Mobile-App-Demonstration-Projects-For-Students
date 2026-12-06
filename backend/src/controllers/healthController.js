import { getHealthStatus } from "../services/healthService.js"; 
export const getHealth = (req, res) => { 
const result = getHealthStatus(); 
return res.status(200).json(result); 
};