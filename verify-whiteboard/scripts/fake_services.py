"""模拟模型（OpenAI 格式）、假向量和假桌面服务。只听 127.0.0.1，每个请求记一行到日志。

用法: fake_services.py <端口> <请求日志> <ext-foundry.json>
模型回答：白板引导官用下面写死的样例；其余步骤用清单里该步骤自带的 mocks。
两处都没有的步骤返回 501，界面应显示失败，不冒充成功。
"""
import hashlib, json, re, sys, threading, time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PORT, LOG, MANIFEST = int(sys.argv[1]), sys.argv[2], sys.argv[3]
LOCK = threading.Lock()
MOCKS = {}


def collect(node):
    if isinstance(node, dict):
        if node.get("kind") == "agent" and node.get("version") and node.get("mocks"):
            MOCKS.setdefault(node["version"], node["mocks"])
        for value in node.values():
            collect(value)
    elif isinstance(node, list):
        for value in node:
            collect(value)


collect(json.load(open(MANIFEST, encoding="utf-8")))


def facilitator(prompt):
    found = re.search(r"sn-([a-z0-9]{4})-1", prompt)
    a, b = (f"sn-{found.group(1)}-{n}" for n in (1, 2)) if found else ("sn-fake-1", "sn-fake-2")
    return {
        "summary": "FAKE MODEL: order flow drafted",
        "recommended_answer": "FAKE MODEL: accept the two notes and one link",
        "follow_question": "FAKE MODEL: what happens when payment fails?",
        "decision": "accept_recommended",
        "notes": [
            {"id": a, "title": "Submit order · SubmitOrder", "plain": "Buyer submits the cart", "role": "command", "seq": 1, "x": 130, "y": 130, "author": "ai"},
            {"id": b, "title": "Order placed · OrderPlaced", "plain": "The order is stored", "role": "event", "seq": 2, "x": 420, "y": 300, "author": "ai"},
        ],
        "pending": [],
        "graph_nodes": [
            {"id": a, "role": "command", "label": {"zh": "提交订单", "en": "Submit order"}},
            {"id": b, "role": "event", "label": {"zh": "订单已提交", "en": "Order placed"}},
        ],
        "graph_edges": [{"from": a, "to": b, "relation": "emits", "tentative": False}],
    }


def answer(messages):
    text = "\n".join(m["content"] if isinstance(m.get("content"), str) else json.dumps(m.get("content"), ensure_ascii=False) for m in messages)
    request_id = version = None
    for m in reversed(messages):
        content = m.get("content")
        if m.get("role") == "user" and isinstance(content, str):
            r = re.search(r'"request_id"\s*:\s*"([^"]+)"', content)
            v = re.search(r'"prompt_version"\s*:\s*"([^"]+)"', content)
            request_id = request_id or (r and r.group(1))
            version = version or (v and v.group(1))
    if version == "foundry-facilitator@2":
        body = facilitator(text)
    elif version in MOCKS:
        body = json.loads(json.dumps(MOCKS[version]))
    else:
        return version, None
    body = {"gen_schema": 1, "request_id": request_id, "prompt_version": version, **body}
    return version, json.dumps(body, ensure_ascii=False)


def vector(text):
    """同一段文字总得到同一个 384 维向量；没有语义，别拿它判断搜索准不准。"""
    raw = b"".join(hashlib.sha256(f"{i}:{text}".encode()).digest() for i in range(12))
    return [(b - 127.5) / 127.5 for b in raw]


class Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def send(self, code, body):
        raw = json.dumps(body, ensure_ascii=False).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(raw)))
        self.end_headers()
        self.wfile.write(raw)

    def note(self, **row):
        with LOCK, open(LOG, "a", encoding="utf-8") as out:
            out.write(json.dumps({"at": time.strftime("%H:%M:%S"), "path": self.path, **row}, ensure_ascii=False) + "\n")

    def do_GET(self):
        if self.path.endswith("/models"):
            return self.send(200, {"object": "list", "data": [{"id": "fake-model", "object": "model"}]})
        self.send(200, {"status": "ok"})

    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers.get("Content-Length") or 0)) or b"{}")
        if self.path.startswith("/computer"):
            self.note(kind="computer", body=body)
            return self.send(200, {"output": {"ok": True, "fake": True, "observation": {"elements": []}}})
        if self.path.endswith("/embeddings"):
            texts = body.get("input") or []
            texts = [texts] if isinstance(texts, str) else texts
            self.note(kind="embedding", count=len(texts))
            return self.send(200, {"data": [{"index": i, "embedding": vector(x)} for i, x in enumerate(texts)]})
        if not self.path.endswith("/chat/completions"):
            self.note(kind="unknown")
            return self.send(404, {"error": {"message": "fake service has no such path"}})
        version, text = answer(body.get("messages") or [])
        self.note(kind="model", prompt_version=version, answered=text is not None, stream=bool(body.get("stream")))
        if text is None:
            return self.send(501, {"error": {"message": f"FAKE MODEL has no sample for {version}"}})
        usage = {"prompt_tokens": 1, "completion_tokens": 1, "total_tokens": 2}
        base = {"id": "fake", "created": int(time.time()), "model": "fake-model"}
        if not body.get("stream"):
            return self.send(200, {**base, "object": "chat.completion", "usage": usage, "choices": [{"index": 0, "finish_reason": "stop", "message": {"role": "assistant", "content": text}}]})
        self.send_response(200)
        self.send_header("Content-Type", "text/event-stream")
        self.end_headers()
        for delta, finish in (({"role": "assistant", "content": text}, None), ({}, "stop")):
            chunk = {**base, "object": "chat.completion.chunk", "choices": [{"index": 0, "delta": delta, "finish_reason": finish}]}
            if finish:
                chunk["usage"] = usage
            self.wfile.write(b"data: " + json.dumps(chunk, ensure_ascii=False).encode() + b"\n\n")
        self.wfile.write(b"data: [DONE]\n\n")


ThreadingHTTPServer(("127.0.0.1", PORT), Handler).serve_forever()
