"""开白板页面的公共动作。只做准备和取证，被检查的操作要在各自脚本里真点真按。

    from wb import Board
    with Board(run_dir) as wb:
        wb.f.locator("#toolNote").click()   # wb.f 是白板 iframe，wb.page 是外壳页
        wb.shot("01-note")
"""
import json, pathlib, re
from playwright.sync_api import sync_playwright, expect

BOARD_PATH = "/?w=Foundry&p=foundry_storming"


class Board:
    def __init__(self, run, headed=False):
        self.run = pathlib.Path(run)
        env = dict(line.split("=", 1) for line in (self.run / "env").read_text().split())
        self.base, self.fake = env["BASE"], env["FAKE"]
        self.evidence = self.run / "evidence"
        self.headed, self.errors = headed, []

    def __enter__(self):
        self._pw = sync_playwright().start()
        self.browser = self._pw.chromium.launch(headless=not self.headed)
        self.context, self.page, self.f = self.open()
        return self

    def __exit__(self, *exc):
        if exc[0]:
            self.shot("FAILED")
        self.browser.close()
        self._pw.stop()

    def open(self, name="Tester", **context_args):
        """开一个全新浏览器身份，过掉欢迎框，返回 (context, page, 白板 frame)。"""
        args = {"viewport": {"width": 1680, "height": 1050}, "locale": "en-US", "accept_downloads": True, **context_args}
        context = self.browser.new_context(**args)
        context.set_default_timeout(8000)
        page = context.new_page()
        page.on("pageerror", lambda e: self.errors.append(str(e)))
        page.goto(self.base + BOARD_PATH)
        field = page.get_by_placeholder("Your name")
        board = page.frame_locator('iframe[src*="foundry-whiteboard"]')
        expect(board.locator("#wbStage")).to_be_visible(timeout=20000)
        page.wait_for_timeout(1500)
        if field.is_visible():
            field.fill(name)
            page.get_by_role("button", name="Continue").click()
            expect(field).to_be_hidden(timeout=15000)
            page.wait_for_timeout(1500)
        return context, page, board

    def api(self, path, body=None, method=None):
        """在页面里调接口（直接 curl 会 401）。只用于准备和核对落库结果。"""
        return self.page.evaluate(
            """async ([p, b, m]) => {
                const r = await fetch(p, {method: m || (b ? 'POST' : 'GET'), headers: {'Content-Type': 'application/json'}, body: b ? JSON.stringify(b) : undefined});
                const t = await r.text(); let j; try { j = JSON.parse(t) } catch (e) { j = t }
                return {status: r.status, body: j};
            }""", [path, body, method])

    def use_fake_model(self):
        """把生成模型指到假模型。这是准备动作，不算检查了模型设置界面。"""
        res = self.api("/api/prefs/llm", {"mode": "user", "user": {"mode": "local", "provider": "custom", "base_url": self.fake + "/v1", "model": "fake-model", "api_key": "fake"}})
        assert res["status"] == 200, res
        self.page.reload()
        expect(self.f.locator("#llmLabel")).to_contain_text("fake-model", timeout=20000)

    def records(self):
        res = self.api("/api/records?module=foundry")
        assert res["status"] == 200, res
        body = res["body"]
        return body if isinstance(body, list) else body.get("records") or body.get("items") or []

    def saved(self, slug):
        """某张画布落库的 (便签, 连线)，已删除的不算。"""
        by_id = {r["id"]: r for r in self.records()}
        live = lambda rows: [x for x in rows or [] if x.get("status") != "dismissed"]
        board, graph = by_id.get(f"foundry-board--{slug}", {}), by_id.get(f"foundry-graph--{slug}", {})
        return live(board.get("fields", {}).get("notes")), live(graph.get("fields", {}).get("edges"))

    def until(self, test, what, seconds=10):
        """落库比画面慢一点，等到条件成立；等不到就报错。"""
        for _ in range(seconds * 4):
            if test():
                return
            self.page.wait_for_timeout(250)
        raise AssertionError("没等到：" + what)

    def new_canvas(self, title, slug, sample=False):
        """从左上角画布菜单新建一张画布。"""
        self.f.locator("#canvasSwitchBtn").click()
        self.f.locator("#newCanvasTitle").fill(title)
        self.f.locator("#newCanvasSlug").fill(slug)
        self.f.locator("#newCanvasSeedTwoDomain").set_checked(sample)
        self.f.locator("#canvasCreateForm button[type=submit]").click()
        expect(self.f.locator("#wbTitle")).to_have_text(title, timeout=15000)

    def add_note(self, title, x, y, plain=""):
        """双击画布空白处贴便签；x、y 从画布左上角算。上方约 110 像素是工具栏，下方约 70 像素是底栏。"""
        stage = self.f.locator("#wbStage").bounding_box()
        self.page.mouse.dblclick(stage["x"] + x, stage["y"] + y)
        title_in = self.f.locator(".wb-sticky-editor-title")
        expect(title_in).to_be_focused()
        self.page.keyboard.type(title)
        self.page.keyboard.press("Enter")
        self.page.keyboard.type(plain or title + " detail")
        self.page.keyboard.press("ControlOrMeta+Enter")
        expect(title_in).to_have_count(0)

    def note(self, title):
        return self.f.locator(".wb-sticky", has=self.f.locator("h4", has_text=re.compile(f"^{re.escape(title)}$")))

    def link(self, source, target):
        """从一张便签右侧圆点拖到另一张便签上。"""
        self.note(source).hover()
        dot = self.note(source).locator(".wb-port[data-port=right]").bounding_box()
        end = self.note(target).bounding_box()
        self.page.mouse.move(dot["x"] + dot["width"] / 2, dot["y"] + dot["height"] / 2)
        self.page.mouse.down()
        self.page.mouse.move(end["x"] + end["width"] / 2, end["y"] + end["height"] / 2, steps=12)
        self.page.mouse.up()

    def shot(self, name, page=None):
        path = self.evidence / (re.sub(r"[^\w.-]", "-", name) + ".png")
        (page or self.page).screenshot(path=str(path))
        return path

    def fake_requests(self):
        log = self.run / "fake-requests.jsonl"
        return [json.loads(x) for x in log.read_text().splitlines()] if log.exists() else []
