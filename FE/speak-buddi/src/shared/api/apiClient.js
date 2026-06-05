import axios from "axios";

// ── Base Axios instance
const apiClient = axios.create({
  baseURL: "http://localhost:5103/api", // URL của BE ASP.NET
  headers: { "Content-Type": "application/json" },
  timeout: 10000,
});

// ── Interceptor để handle lỗi auth nếu có
apiClient.interceptors.response.use(
  (response) => response,
  (error) => Promise.reject(error)
);

export default apiClient;
