"""三项可直接重跑的检查。用法: checks.py <运行目录> <notes|compile|room>
每项用自己的实例：当前画布和房间是整个实例共用的，放一起跑会互相影响。
"""
import json, pathlib, sys
from wb import Board, expect


def notes(wb):
    """便签、箭头、撤销；刷新后还在。"""
    f, keys = wb.f, wb.page.keyboard
    wb.new_canvas("Check notes", "check-notes")
    wb.add_note("Submit order", 350, 400, "Buyer submits the cart")
    wb.add_note("Order placed", 800, 400)
    wb.shot("notes-1-two-notes")
    wb.link("Submit order", "Order placed")
    expect(f.locator("#edgesGroup .wb-edge-group")).to_have_count(1)
    wb.shot("notes-2-linked")
    wb.until(lambda: [len(x) for x in wb.saved("check-notes")] == [2, 1], "2 张便签 1 条线已落库")
    keys.press("ControlOrMeta+z")
    expect(f.locator("#edgesGroup .wb-edge-group")).to_have_count(0)
    expect(wb.note("Submit order")).to_be_visible()
    wb.until(lambda: [len(x) for x in wb.saved("check-notes")] == [2, 0], "撤销后只少了线")
    wb.shot("notes-3-link-undone")
    wb.page.reload()
    expect(wb.note("Submit order")).to_be_visible(timeout=20000)
    expect(wb.note("Order placed")).to_be_visible()
    expect(f.locator("#edgesGroup .wb-edge-group")).to_have_count(0)
    wb.shot("notes-4-after-reload")


def compile(wb):
    """破冰提案 -> 采纳 -> 编译安装 -> 试运行 -> 打开应用。模型是假的。"""
    f, page = wb.f, wb.page
    wb.use_fake_model()
    # 清单自带的样例应用固定叫 u.field-ops，slug 必须是 field-ops 才对得上
    wb.new_canvas("Field Ops", "field-ops")
    f.locator("#aiPromptInput").fill("draft an order flow")
    f.locator("#aiSubmitBtn").click()
    expect(f.locator("#proposalTray")).to_contain_text("FAKE MODEL", timeout=20000)
    wb.shot("compile-1-proposal")
    assert wb.saved("field-ops") == ([], []), "没点采纳就写进画布了"
    f.locator("#propConfirmBtn").click()
    expect(f.locator(".wb-sticky")).to_have_count(2)
    wb.until(lambda: [len(x) for x in wb.saved("field-ops")] == [2, 1], "采纳后 2 张便签 1 条线已落库")
    wb.shot("compile-2-accepted")
    f.locator("#compileBtn").click()
    expect(f.locator("#studioStatusPill")).to_have_text("Synthesized and mounted · u.field-ops", timeout=45000)
    preview = f.frame_locator("#studioPreviewFrame")
    expect(preview.get_by_text("Sector Task Board").first).to_be_visible(timeout=15000)
    wb.shot("compile-3-installed")
    f.locator("#studioTabRuns").click()
    runs = f.locator("#studioRunsPanel")
    runs.get_by_text("Dry-run").click()
    runs.get_by_role("button", name="▶ Trigger / interaction debug").click()
    card = runs.locator(".wb-run-card").first
    expect(card).to_contain_text("plan-route")
    expect(card).to_contain_text("dryrun")
    wb.shot("compile-4-dry-run-asks")
    status, apply = card.locator(".wb-run-status"), card.get_by_role("button", name="✓ Write and apply")
    for _ in range(20):
        if apply.count() or status.inner_text().lower() == "failed":
            break
        quick, text = card.get_by_role("button", name="Quick draft"), card.locator("input[type=text]")
        if quick.count():
            quick.click()
        elif text.count():
            text.first.fill("North ridge")
            card.get_by_role("button", name="Send reply").click()
        page.wait_for_timeout(700)
    apply.click()
    expect(status).to_have_text("Finished", ignore_case=True, timeout=15000)
    wb.shot("compile-5-dry-run-finished")
    with wb.context.expect_page() as opened:
        f.locator("#studioOpenAppLink").click()
    app = opened.value
    expect(app.get_by_text("Sector Task Board").first).to_be_visible(timeout=15000)
    wb.shot("compile-6-app-opened", app)
    seen = {r.get("prompt_version") for r in wb.fake_requests() if r.get("answered")}
    assert {"foundry-facilitator@2", "foundry-synth-pages@2"} <= seen, seen


def room(wb):
    """房主和访客同屏，互相看见便签，结算后写回画布。"""
    f = wb.f
    wb.new_canvas("Check room", "check-room")
    f.locator("#roomBtn").click()
    f.locator("#roomMemberInput").fill("Alice")
    f.locator("#roomToggleBtn").click()
    invite = f.locator("#roomInviteInput")
    expect(invite).to_be_visible()
    url = invite.input_value()
    f.locator("#roomBtn").click()
    context = wb.browser.new_context(viewport={"width": 1500, "height": 950}, locale="en-US")
    context.set_default_timeout(8000)
    guest = context.new_page()
    guest.goto(url)
    board = guest.frame_locator('iframe[src*="foundry-whiteboard"]')
    expect(board.locator("#guestNameModal")).to_be_visible(timeout=15000)
    wb.shot("room-1-guest-asked-name", guest)
    board.locator("#guestNameInput").fill("Bob")
    board.locator("#guestNameSubmitBtn").click()
    expect(board.locator("#guestNameModal")).to_be_hidden()
    wb.add_note("From Alice", 350, 400)
    expect(board.locator("h4", has_text="From Alice")).to_be_visible(timeout=15000)
    host = wb.page, wb.f
    wb.page, wb.f = guest, board
    wb.add_note("From Bob", 700, 400)
    wb.page, wb.f = host
    expect(f.locator("h4", has_text="From Bob")).to_be_visible(timeout=15000)
    f.locator("#roomBtn").click()
    expect(f.locator("#roomMembersList")).to_contain_text("Alice")
    expect(f.locator("#roomMembersList")).to_contain_text("Bob")
    wb.shot("room-2-host-sees-both")
    wb.shot("room-3-guest-sees-both", guest)
    f.locator("#roomSettleBtn").click()
    expect(f.locator("#wbToast")).to_contain_text("Saved the room board")
    wb.page.reload()
    expect(wb.note("From Alice")).to_be_visible(timeout=20000)
    expect(wb.note("From Bob")).to_be_visible()
    assert wb.api("/api/local/room/state")["body"].get("active") is False, "结算后房间没关"
    wb.until(lambda: {n["title"] for n in wb.saved("check-room")[0]} == {"From Alice", "From Bob"}, "两张便签都已落库")
    wb.shot("room-4-settled-after-reload")


CHECKS = {"notes": notes, "compile": compile, "room": room}

if __name__ == "__main__":
    run, name = sys.argv[1], sys.argv[2]
    result = {"check": name, "ok": False}
    try:
        with Board(run) as wb:
            CHECKS[name](wb)
            assert not wb.errors, f"页面脚本报错：{wb.errors}"
        result["ok"] = True
    except BaseException as err:
        result["error"] = str(err)[:1500]
    result["commits"] = (pathlib.Path(run) / "evidence/commits.txt").read_text().splitlines()
    (pathlib.Path(run) / f"evidence/{name}.json").write_text(json.dumps(result, ensure_ascii=False, indent=2))
    print(("通过 " if result["ok"] else "没过 ") + name, result.get("error", ""))
    sys.exit(0 if result["ok"] else 1)
