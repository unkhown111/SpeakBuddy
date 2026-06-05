import apiClient from "../../../shared/api/apiClient";

// ── Lấy tất cả topics theo levels (cho roadmap — không có user state)
export async function getTopicsWithLevels() {
  const { data } = await apiClient.get("/topics");
  return data; // LevelWithTopicsDto[]
}

// ── Lấy roadmap của 1 user kèm state done/current/locked
export async function getRoadmap(userId) {
  const { data } = await apiClient.get(`/topics/roadmap/${userId}`);
  return data; // RoadmapLevelDto[]
}

// ── Lấy chi tiết 1 topic kèm words
export async function getTopicDetail(topicId) {
  const { data } = await apiClient.get(`/topics/${topicId}`);
  return data; // TopicDetailDto
}

// ── Lấy words của topic
export async function getTopicWords(topicId) {
  const { data } = await apiClient.get(`/topics/${topicId}/words`);
  return data; // WordDto[]
}
