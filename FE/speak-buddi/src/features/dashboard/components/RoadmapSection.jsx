import { useState, useEffect, useRef } from "react";
import { useNavigate } from "react-router-dom";
import { COLORS, FONTS } from "../../../shared/constants/theme";

const WAVE = ["left", "center", "right", "center"];

function getPos(indexWithinLevel) {
  return WAVE[indexWithinLevel % WAVE.length];
}
/* ── Geometry ── */
const NODE_R = 33;
const GAP = 10;
const CR = 52;
const ROW_H = 130;
const LEVEL_H = 52;

// Màu mặc định theo thứ tự level nếu API không trả về màu
const LEVEL_COLORS = [
  COLORS.emerald, COLORS.sky, COLORS.amber, COLORS.coral, "#8B5CF6", "#059669",
];
const NODE_COLORS = [
  "#FF6244", "#00C0B4", "#ED5BAA", "#FFB617", "#7BC537",
  "#00B1DF", "#2B8CE3", "#9B7AE2", "#C54CB9", "#ED3044",
];

// buildItems: chuyển data từ API → format nội bộ để render SVG roadmap
// apiLevels: RoadmapLevelDto[] trả về từ GET /api/topics/roadmap/{userId}
function buildItems(apiLevels) {
  const items = [];

  if (!apiLevels || apiLevels.length === 0) return items;

  apiLevels.forEach((lv, lvIdx) => {
    const levelColor = LEVEL_COLORS[lvIdx % LEVEL_COLORS.length];
    items.push({ type: "header", level: lv.name, color: levelColor });

    lv.topics.forEach((topic, i) => {
      const nodeColor = NODE_COLORS[i % NODE_COLORS.length];
      items.push({
        type: "node",
        node: {
          id:           topic.id,
          color:        nodeColor,
          emoji:        topic.emoji ?? "📖",
          label:        topic.name,
          state:        topic.state ?? "locked",   // done | current | locked (từ API)
          xp:           (topic.wordsMastered ?? 0) * 10,
          lessons:      topic.wordCount ?? 0,
          vocab:        topic.wordCount ?? 0,
          grammar:      0,
          words:        [],                         // fetch riêng khi mở Modal
          grammarTopics: [],
          pos:          getPos(i),
        },
      });
    });
  });

  return items;
}

function computeLayout(items) {
  let y = 0;
  const result = items.map(item => {
    if (item.type === "header") {
      const cy = y + LEVEL_H / 2;
      y += LEVEL_H;
      return { ...item, cy };
    } else {
      const cy = y + ROW_H / 2;
      y += ROW_H;
      return { ...item, cy };
    }
  });
  return { layout: result, totalH: y };
}

function getCX(pos, trackW) {
  const L = trackW * 0.25;
  const C = trackW * 0.5;
  const R = trackW * 0.75;
  if (pos === "left") return L;
  if (pos === "right") return R;
  return C;
}

function buildPath(x1, cy1, x2, cy2) {
  const sy = cy1 + NODE_R + GAP;
  const ey = cy2 - NODE_R - GAP;

  // nếu cùng cột thì vẽ thẳng
  if (Math.abs(x1 - x2) < 1) {
    return `M ${x1} ${sy} L ${x2} ${ey}`;
  }

  const midY = (sy + ey) / 2;

  return `
    M ${x1} ${sy}
    C ${x1} ${midY},
      ${x2} ${midY},
      ${x2} ${ey}
  `;
}

/* ── Lesson Detail Modal (like image 2) ── */
function LessonModal({ node, onClose }) {
  if (!node) return null;
  const navigate = useNavigate();
  const isDone = node.state === "done";
  const isCurrent = node.state === "current";
  const isLocked = node.state === "locked";
  const [hoveredWord, setHoveredWord] = useState(null);

  // State lưu trữ words của topic (nếu load từ API)
  const [modalWords, setModalWords] = useState(node.words || []);
  const [loadingWords, setLoadingWords] = useState(false);

  useEffect(() => {
    if (isLocked) return;
    // Nếu node.id có (từ API) và words đang rỗng thì đi fetch
    if (node.id && (!node.words || node.words.length === 0)) {
      setLoadingWords(true);
      import("../services/roadmapService")
        .then(({ getTopicWords }) => getTopicWords(node.id))
        .then((data) => {
          if (data && data.length > 0) {
            // Map mảng WordDto sang mảng chuỗi để tương thích code cũ
            setModalWords(data.map(w => w.word));
          }
        })
        .catch(console.error)
        .finally(() => setLoadingWords(false));
    }
  }, [node]);

  function goToSpeaking() {
    onClose();
    navigate("/speaking", {
      state: {
        topic: {
          id: node.id,
          label: node.label,
          emoji: node.emoji,
          color: node.color,
          vocab: node.vocab,
          grammar: node.grammar,
          words: modalWords, // dùng từ đã fetch
          grammarTopics: node.grammarTopics,
        },
      },
    });
  }

  function goToSpeakingWord(word) {
    onClose();
    navigate("/speaking", {
      state: {
        singleWord: {
          word,
          topicLabel: node.label,
          topicColor: node.color,
          topicEmoji: node.emoji,
        },
      },
    });
  }

  function goToSpeakingChunk(chunkIndex, chunkWords) {
    onClose();
    navigate("/speaking", {
      state: {
        topic: {
          id: node.id,
          label: `${node.label} (Part ${chunkIndex + 1})`,
          emoji: node.emoji,
          color: node.color,
          vocab: chunkWords.length,
          grammar: node.grammar,
          words: chunkWords, 
          grammarTopics: node.grammarTopics,
        },
      },
    });
  }

  return (
    <div
      onClick={onClose}
      style={{
        position: "fixed", inset: 0,
        background: "rgba(13,31,45,0.5)",
        display: "flex", alignItems: "center", justifyContent: "center",
        zIndex: 1000,
      }}
    >
      <div
        onClick={e => e.stopPropagation()}
        style={{
          width: "min(400px, 92vw)",
          borderRadius: 24,
          overflow: "hidden",
          boxShadow: "0 24px 64px rgba(0,0,0,0.22)",
          fontFamily: FONTS.body,
          background: "white",
        }}
      >
        {/* Header banner — màu theo node */}
        <div style={{
          background: node.color,
          padding: "28px 24px 24px",
          textAlign: "center",
          position: "relative",
        }}>
          <button
            onClick={onClose}
            style={{
              position: "absolute", top: 14, right: 14,
              width: 28, height: 28, borderRadius: "50%",
              background: "rgba(255,255,255,0.25)", border: "none",
              color: "white", fontSize: 14, cursor: "pointer",
              display: "flex", alignItems: "center", justifyContent: "center",
            }}
          >✕</button>

          <div style={{ fontSize: 40, marginBottom: 10 }}>{node.emoji}</div>
          <h2 style={{
            fontFamily: FONTS.display,
            fontSize: 22, fontWeight: 700,
            color: "white", margin: "0 0 6px",
          }}>{node.label}</h2>
          <p style={{ fontSize: 13, color: "rgba(255,255,255,0.85)", margin: "0 0 14px" }}>
            Learn how to communicate naturally about this topic.
          </p>
          <div style={{ display: "flex", justifyContent: "center", gap: 12 }}>
            <span style={{
              background: "rgba(255,255,255,0.22)", color: "white",
              borderRadius: 99, padding: "4px 14px",
              fontSize: 13, fontWeight: 600,
            }}>📚 {node.vocab} Words</span>
            <span style={{
              background: "rgba(255,255,255,0.22)", color: "white",
              borderRadius: 99, padding: "4px 14px",
              fontSize: 13, fontWeight: 600,
            }}>📝 {node.grammar} Grammar</span>
          </div>
        </div>

        {/* Body */}
        <div style={{ padding: "20px 24px 24px" }}>

          {/* Bài tập */}
          <div style={{ marginBottom: 18 }}>
            <p style={{ fontSize: 11, fontWeight: 700, color: node.color, letterSpacing: 0.8, marginBottom: 10 }}>
              Lessons
            </p>
            <div style={{ display: "flex", gap: 10 }}>
              <div style={{
                display: "flex", alignItems: "center", gap: 7,
                border: `1.5px solid ${node.color}`, borderRadius: 99,
                padding: "7px 14px", cursor: "pointer",
              }}>
                <span style={{ fontSize: 16 }}>📖</span>
                <span style={{ fontSize: 13, fontWeight: 600, color: node.color }}>Lesson</span>
              </div>
              <div style={{
                display: "flex", alignItems: "center", gap: 7,
                border: "1.5px solid #8B5CF6", borderRadius: 99,
                padding: "7px 14px", cursor: "pointer",
              }}>
                <span style={{ fontSize: 16 }}>🎯</span>
                <span style={{ fontSize: 13, fontWeight: 600, color: "#8B5CF6" }}>Practice</span>
              </div>
            </div>
          </div>

          {/* Ngữ pháp */}
          {!isLocked && node.grammarTopics && (
            <div style={{ marginBottom: 18 }}>
              <p style={{ fontSize: 11, fontWeight: 700, color: node.color, letterSpacing: 0.8, marginBottom: 8 }}>
                GRAMMAR PRACTICE
              </p>
              {node.grammarTopics.map((g, i) => (
                <div key={i} style={{
                  display: "flex", alignItems: "center", gap: 10,
                  padding: "10px 14px",
                  border: "1px solid #EEEEE8", borderRadius: 12,
                  marginBottom: 6,
                }}>
                  <span style={{ fontSize: 18 }}>📗</span>
                  <span style={{ fontSize: 13, color: COLORS.navyMid }}>{g}</span>
                </div>
              ))}
            </div>
          )}

          {/* Từ vựng – clickable */}
          {!isLocked && (modalWords.length > 0 || loadingWords) && (
            <div style={{ marginBottom: 20 }}>
              <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", marginBottom: 12 }}>
                <p style={{ fontSize: 11, fontWeight: 700, color: node.color, letterSpacing: 0.8, margin: 0 }}>
                  VOCABULARY PRACTICE
                </p>
                <span style={{ fontSize: 10, color: COLORS.stoneLight, fontStyle: "italic" }}>
                  {loadingWords ? "Loading words..." : "Select a block to practice"}
                </span>
              </div>
              <div className="vocab-scroll" style={{
                display: "grid",
                gridTemplateColumns: "1fr", // use 1 column for blocks since they contain text previews
                gap: 10,
                maxHeight: "180px", // Enables scrolling
                overflowY: "auto",
                paddingRight: "6px",
                marginRight: "-6px", // Offset for padding to align scrollbar perfectly
              }}>
                {loadingWords ? (
                  <div style={{ fontSize: 13, color: COLORS.stoneLight, padding: "8px 0" }}>Loading...</div>
                ) : (
                  Array.from({ length: Math.ceil(modalWords.length / 10) }).map((_, i) => {
                    const start = i * 10;
                    const chunk = modalWords.slice(start, start + 10);
                    const isHovered = hoveredWord === `chunk-${i}`;
                    return (
                      <button
                        key={i}
                        onMouseEnter={() => setHoveredWord(`chunk-${i}`)}
                        onMouseLeave={() => setHoveredWord(null)}
                        onClick={() => goToSpeakingChunk(i, chunk)}
                        style={{
                          display: "flex", flexDirection: "column", gap: 8,
                          padding: "14px 16px",
                          border: `1.5px solid ${isHovered ? node.color : "#EEEEE8"}`,
                          borderRadius: 16,
                          background: isHovered ? `${node.color}0A` : "white",
                          cursor: "pointer",
                          transition: "all 0.2s ease",
                          transform: isHovered ? "translateY(-2px)" : "none",
                          boxShadow: isHovered ? `0 6px 16px ${node.color}20` : "0 2px 4px rgba(0,0,0,0.02)",
                          width: "100%", textAlign: "left",
                        }}
                      >
                        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", width: "100%" }}>
                          <div style={{ fontSize: 15, fontWeight: 700, color: node.color }}>
                            Part {i + 1}
                          </div>
                          <span style={{
                            fontSize: 11,
                            fontWeight: 700,
                            color: isHovered ? "white" : node.color,
                            background: isHovered ? node.color : `${node.color}15`,
                            padding: "3px 10px",
                            borderRadius: 12,
                            transition: "all 0.2s",
                          }}>
                            {chunk.length} words
                          </span>
                        </div>
                        <div style={{ 
                          fontSize: 13, 
                          color: COLORS.stone, 
                          lineHeight: 1.5, 
                          marginTop: 2, 
                          display: "-webkit-box", 
                          WebkitLineClamp: 2, 
                          WebkitBoxOrient: "vertical", 
                          overflow: "hidden" 
                        }}>
                          {chunk.join(", ")}
                        </div>
                      </button>
                    );
                  })
                )}
              </div>
            </div>
          )}


          {/* CTA button */}
          {isLocked ? (
            <div style={{ textAlign: "center" }}>
              <div style={{
                background: "#F5F5F0", borderRadius: 16,
                padding: "16px 20px", marginBottom: 12,
              }}>
                <div style={{ fontSize: 24, marginBottom: 8 }}>🔒</div>
                <p style={{ fontSize: 14, fontWeight: 700, color: COLORS.navy, margin: "0 0 4px" }}>
                  Lesson Locked
                </p>
                <p style={{ fontSize: 13, color: COLORS.stone, margin: 0, lineHeight: 1.5 }}>
                  Complete previous lessons on your learning path to unlock this topic.
                </p>
              </div>
            </div>
          ) : (
            <button
              onClick={goToSpeaking}
              style={{
                width: "100%", padding: "14px 0",
                borderRadius: 16, border: "none",
                background: node.color, color: "white",
                fontFamily: FONTS.body, fontSize: 15, fontWeight: 700,
                cursor: "pointer", boxShadow: `0 -4px 0 0 rgba(0,0,0,0.18) inset`,
              }}>
              {isDone ? "Review with Speaking" : "Start Speaking"}
            </button>
          )}
        </div>
      </div>
    </div>
  );
}

/* ── Node Button ── */
function NodeButton({ node, cx, cy, onOpen }) {
  const [hovered, setHovered] = useState(false);
  const isLocked = node.state === "locked";
  const isDone = node.state === "done";
  const isCurrent = node.state === "current";
  const fill = isLocked ? "#C8C8C0" : node.color;
  const D = NODE_R * 2;

  return (
    <div style={{ position: "absolute", left: cx - NODE_R, top: cy - NODE_R, width: D, height: D, zIndex: 10 }}>
      <div style={{ position: "relative", display: "flex", flexDirection: "column", alignItems: "center" }}>
        <button
          onMouseEnter={() => setHovered(true)}
          onMouseLeave={() => setHovered(false)}
          onClick={() => onOpen(node)}
          style={{
            width: D, height: D, borderRadius: "50%", border: "none",
            background: fill, cursor: "pointer",
            display: "flex", alignItems: "center", justifyContent: "center",
            fontSize: 22, position: "relative",
            boxShadow: `0 -5px 0 0 rgba(0,0,0,${isLocked ? 0.08 : 0.20}) inset`,
            transform: hovered && !isLocked ? "translateY(-2px) scale(1.06)" : "translateY(0)",
            transition: "transform 0.12s",
            ...(isCurrent && { outline: "5px solid rgba(14,165,233,0.22)", outlineOffset: 3 }),
          }}
        >
          <span style={{ filter: isLocked ? "grayscale(1) opacity(.5)" : "none", lineHeight: 1 }}>
            {node.emoji}
          </span>
          {isDone && (
            <div style={{
              position: "absolute", top: -2, right: -4,
              width: 20, height: 20, borderRadius: "50%",
              background: COLORS.emerald, border: "2.5px solid white",
              display: "flex", alignItems: "center", justifyContent: "center",
              fontSize: 9, color: "white", fontWeight: 800,
            }}>✓</div>
          )}
          {isLocked && (
            <div style={{
              position: "absolute", top: -2, right: -4,
              width: 20, height: 20, borderRadius: "50%",
              background: COLORS.navyMid, border: "2px solid white",
              display: "flex", alignItems: "center", justifyContent: "center", fontSize: 8,
            }}>🔒</div>
          )}
        </button>
        <p style={{
          position: "absolute", top: D + 6, left: "50%",
          transform: "translateX(-50%)",
          fontFamily: FONTS.body, fontSize: 11, fontWeight: 700,
          color: isLocked ? COLORS.stone : COLORS.navy,
          textAlign: "center", width: 82, margin: 0,
          lineHeight: 1.3, whiteSpace: "normal", pointerEvents: "none",
        }}>{node.label}</p>
      </div>
    </div>
  );
}

// ── Test Users (dùng khi chưa có auth thật) ──
const TEST_USERS = [
  { id: "b1111111-1111-1111-1111-111111111101", label: "Nguyễn An  (B1)",  level: "B1" },
  { id: "b2222222-2222-2222-2222-222222222202", label: "Trần Bích  (A2)",  level: "A2" },
  { id: "c3333333-3333-3333-3333-333333333303", label: "Hoàng Long (B2)",  level: "B2" },
];

/* ── Main ── */
export default function RoadmapSection() {
  const [activeNode, setActiveNode]   = useState(null);
  const [trackW, setTrackW]           = useState(320);
  const [apiLevels, setApiLevels]     = useState(null);
  const [apiLoading, setApiLoading]   = useState(true);
  const [apiError, setApiError]       = useState(false);
  const containerRef                   = useRef(null);

  // Dev mode: đọc userId từ localStorage để dễ switch user khi test
  // Mặc định: Nguyễn An (B1) — user đầu tiên trong DB
  const DEFAULT_USER_ID = TEST_USERS[0].id;
  const [activeUserId, setActiveUserId] = useState(
    () => localStorage.getItem("devUserId") || DEFAULT_USER_ID
  );

  function switchUser(userId) {
    localStorage.setItem("devUserId", userId);
    setActiveUserId(userId);
    setApiLevels(null);
    setApiLoading(true);
    setApiError(false);
  }

  useEffect(() => {
    setApiLoading(true);
    setApiError(false);
    import("../services/roadmapService")
      .then(({ getRoadmap }) => getRoadmap(activeUserId))
      .then((levels) => {
        // API trả về dữ liệu hợp lệ
        if (levels && levels.length > 0) {
          setApiLevels(levels);
        } else {
          // API thành công nhưng trả về mảng rỗng
          setApiError(true);
        }
      })
      .catch(() => setApiError(true))
      .finally(() => setApiLoading(false));
  }, [activeUserId]);

  useEffect(() => {
    const el = containerRef.current;
    if (!el) return;
    const obs = new ResizeObserver(([entry]) => {
      const w = entry.contentRect.width;
      setTrackW(Math.min(w, 480));
    });
    obs.observe(el);
    return () => obs.disconnect();
  }, []);

  // Dùng data API nếu có, không thì dùng hardcode
  const items = buildItems(apiLevels);
  const { layout, totalH } = computeLayout(items);
  const nodeItems = layout.filter(i => i.type === "node");

  const trackPaths = [];
  for (let i = 0; i < nodeItems.length - 1; i++) {
    const a = nodeItems[i];
    const b = nodeItems[i + 1];
    const active = a.node.state === "done" || a.node.state === "current";
    trackPaths.push({
      d: buildPath(getCX(a.node.pos, trackW), a.cy, getCX(b.node.pos, trackW), b.cy),
      color: active ? `${COLORS.emerald}70` : "#DEDED8",
    });
  }

  // Lấy tất cả nodes từ items đã build (không phụ thuộc vào format API hay hardcode)
  const allNodes = nodeItems.map(i => i.node);
  const doneCount = allNodes.filter(n => n.state === "done").length;
  const progress = allNodes.length > 0 ? Math.round(doneCount / allNodes.length * 100) : 0;


  return (
    <>
      <style>{`
        @import url('https://fonts.googleapis.com/css2?family=Playfair+Display:wght@700&family=DM+Sans:wght@400;500;700&display=swap');
        .rm-section { padding: 4px 0 60px; }
        .rm-hdr h2 { font-family:'Playfair Display',Georgia,serif; font-size:22px; color:#0D1F2D; margin:0 0 4px; }
        .rm-hdr p  { font-family:'DM Sans',sans-serif; font-size:13px; color:#8A8A82; margin:0; }
        .rm-stats  { display:flex; gap:10px; margin:16px 0 28px; }
        .rm-stat   { flex:1; background:white; border:1px solid #EDEDEA; border-radius:14px; padding:10px 14px; text-align:center; }
        .rm-stat .val { font-family:'DM Sans',sans-serif; font-size:20px; font-weight:700; color:#0D1F2D; display:block; }
        .rm-stat .lbl { font-family:'DM Sans',sans-serif; font-size:11px; color:#8A8A82; display:block; margin-top:2px; }
        @keyframes rm-spin { to { transform: rotate(360deg); } }
        .rm-loading { display:flex; align-items:center; justify-content:center; gap:8px; padding:40px 0; font-family:'DM Sans',sans-serif; font-size:13px; color:#8A8A82; }
        .rm-spinner { width:18px; height:18px; border:2px solid #DEDED8; border-top-color:#0D1F2D; border-radius:50%; animation:rm-spin 0.7s linear infinite; }
        .rm-api-badge { display:inline-flex; align-items:center; gap:5px; font-family:'DM Sans',sans-serif; font-size:11px; color:#059669; background:#F0FDF4; border:1px solid #BBF7D0; border-radius:20px; padding:2px 10px; margin-left:8px; }
        
        /* Custom scrollbar for vocab blocks */
        .vocab-scroll::-webkit-scrollbar { width: 5px; }
        .vocab-scroll::-webkit-scrollbar-track { background: transparent; }
        .vocab-scroll::-webkit-scrollbar-thumb { background: #E2E2D9; border-radius: 10px; }
        .vocab-scroll::-webkit-scrollbar-thumb:hover { background: #C8C8C0; }
      `}</style>

      <div className="rm-section" ref={containerRef}>
        <div className="rm-hdr">
          <h2>
            Learning Path
            {apiLevels && !apiLoading && (
              <span className="rm-api-badge">🌐 Live</span>
            )}
            {apiError && !apiLoading && (
              <span style={{ fontSize: 11, color: "#E53E3E", marginLeft: 8, fontFamily: "'DM Sans',sans-serif", fontWeight: 500 }}>
                ⚠ API error — kiểm tra backend
              </span>
            )}
          </h2>
          <p>
            {apiLoading
              ? "Loading lessons…"
              : `${allNodes.length} lessons · ${doneCount} completed`}
          </p>

          {/* ── Dev User Switcher (xóa khi có auth thật) ── */}
          <div style={{
            display: "flex", alignItems: "center", gap: 6,
            marginTop: 10, flexWrap: "wrap",
          }}>
            <span style={{ fontSize: 10, color: "#8A8A82", fontFamily: "'DM Sans',sans-serif", fontWeight: 600 }}>🧪 TEST USER:</span>
            {TEST_USERS.map(u => (
              <button
                key={u.id}
                onClick={() => switchUser(u.id)}
                style={{
                  fontSize: 10, padding: "3px 10px",
                  borderRadius: 20, border: "1px solid",
                  borderColor: activeUserId === u.id ? "#059669" : "#DEDED8",
                  background: activeUserId === u.id ? "#F0FDF4" : "white",
                  color: activeUserId === u.id ? "#059669" : "#8A8A82",
                  fontFamily: "'DM Sans',sans-serif", fontWeight: 600,
                  cursor: "pointer",
                }}
              >
                {u.label}
              </button>
            ))}
          </div>
        </div>

        {apiLoading ? (
          <div className="rm-loading">
            <span className="rm-spinner" />
            Loading your roadmap…
          </div>
        ) : (
          <div style={{ position: "relative", width: trackW, height: totalH + 80, margin: "0 auto" }}>
            <svg width={trackW} height={totalH + 80} viewBox={`0 0 ${trackW} ${totalH + 80}`}
              style={{ position: "absolute", top: 0, left: 0 }}>

              {trackPaths.map((tp, i) => (
                <path key={i} d={tp.d} stroke={tp.color} strokeWidth="5"
                  strokeLinecap="round" strokeLinejoin="round" fill="none" />
              ))}

              {layout.map((item, i) => {
                if (item.type !== "header") return null;
                const cy = item.cy;
                const cx = trackW / 2;
                return (
                  <g key={i}>
                    <line x1={10} y1={cy} x2={cx - 58} y2={cy} stroke="rgba(11,73,131,0.15)" strokeWidth="1" />
                    <line x1={cx + 58} y1={cy} x2={trackW - 10} y2={cy} stroke="rgba(11,73,131,0.15)" strokeWidth="1" />
                    <rect x={cx - 54} y={cy - 13} width={108} height={26} rx={13}
                      fill="white" stroke={`${item.color}40`} strokeWidth="1.5" />
                    <circle cx={cx - 34} cy={cy} r={4} fill={item.color} />
                    <text x={cx - 24} y={cy + 4}
                      fontFamily="'DM Sans',sans-serif" fontSize="11" fontWeight="700"
                      fill={COLORS.navyMid}>
                      {item.level}
                    </text>
                  </g>
                );
              })}

              <g transform={`translate(${trackW / 2}, ${totalH + 36})`}>
                <circle r="28" fill="#FFF7E0" stroke="#FFD70055" strokeWidth="2" />
                <circle r="22" fill="#FFD700" />
                <text textAnchor="middle" dominantBaseline="central" fontSize="20">🏆</text>
              </g>
            </svg>

            {nodeItems.map(({ node, cy }) => (
              <NodeButton
                key={node.id}
                node={node}
                cx={getCX(node.pos, trackW)}
                cy={cy}
                onOpen={setActiveNode}
              />
            ))}
          </div>
        )}
      </div>

      {activeNode && <LessonModal node={activeNode} onClose={() => setActiveNode(null)} />}
    </>
  );
}
