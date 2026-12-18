#!/usr/bin/env python3
"""Python runner and input validator for hr-severance-jobloss-allowance."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "064",
  "slug": "hr-severance-jobloss-allowance",
  "title": "Tính Trợ cấp thôi việc và Trợ cấp mất việc làm chính xác",
  "description": "Xác định điều kiện hưởng, tách thời gian không tính trợ cấp (đã đóng BHTN, nghỉ thai sản/hưởng hưu) và tính toán chính xác mức Trợ cấp thôi việc (0.5 tháng/năm) hoặc Trợ cấp mất việc làm (01 tháng/năm, tối thiểu 02 tháng) theo BLLĐ 2019.",
  "category": "Nhân sự, Lao động, Lương & BHXH 2026",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Lý do chấm dứt HĐLĐ",
      "detail": "Thôi việc thông thường (Điều 34 khoản 1,2,3,4,6,7,9,10; Điều 35; Điều 36) hay Mất việc làm (Điều 34 khoản 11 - cơ cấu, kinh tế, sáp nhập)."
    },
    {
      "field": "Tổng thời gian làm việc thực tế",
      "detail": "Từ ngày bắt đầu làm việc (gồm cả thử việc, học nghề nếu có, các HĐLĐ nối tiếp) đến ngày chấm dứt."
    },
    {
      "field": "Tổng thời gian đã đóng BHTN và đã chi trả trợ cấp",
      "detail": "Số tháng đã tham gia BHTN (từ 01/01/2009 trở đi, trừ các giai đoạn miễn đóng BHTN như nghỉ thai sản, nghỉ ốm từ 14 ngày trở lên trong tháng, nghỉ không lương từ 14 ngày trở lên)."
    },
    {
      "field": "Bình quân tiền lương 06 tháng liền kề",
      "detail": "Tiền lương theo HĐLĐ bình quân của 06 tháng liền kề trước khi NLĐ thôi việc hoặc mất việc làm."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Kiểm tra điều kiện hưởng Trợ cấp thôi việc hoặc Mất việc làm",
      "actions": [
        "Điều kiện chung: NLĐ đã làm việc thường xuyên cho NSDLĐ từ đủ 12 tháng trở lên.",
        "Loại trừ trường hợp KHÔNG được hưởng trợ cấp thôi việc: NLĐ bị sa thải theo Điều 125; NLĐ đơn phương chấm dứt trái luật; NLĐ đủ điều kiện hưởng lương hưu (đã có quy định riêng); NLĐ nước ngoài bị trục xuất."
      ]
    },
    {
      "stepTitle": "Tính Thời gian làm việc để tính trợ cấp",
      "actions": [
        "Công thức: Thời gian tính trợ cấp = Tổng thời gian đã làm việc thực tế - Thời gian đã tham gia BHTN - Thời gian làm việc đã được NSDLĐ chi trả trợ cấp thôi việc/mất việc trước đó.",
        "Kiểm tra kỹ các tháng NLĐ nghỉ thai sản, nghỉ ốm hưởng BHXH không đóng BHTN: theo Nghị định 145/2020/NĐ-CP, thời gian nghỉ hưởng chế độ BHXH vẫn được cộng vào tổng thời gian làm việc và KHÔNG bị trừ (vì không đóng BHTN)."
      ]
    },
    {
      "stepTitle": "Áp dụng quy tắc làm tròn năm",
      "actions": [
        "Thời gian tính trợ cấp có lẻ từ đủ 01 tháng đến dưới 06 tháng được tính bằng 1/2 năm (0.5 năm).",
        "Thời gian tính trợ cấp có lẻ từ đủ 06 tháng trở lên được tính bằng 01 năm."
      ]
    },
    {
      "stepTitle": "Tính số tiền trợ cấp và kiểm tra mức sàn mất việc làm",
      "actions": [
        "Trợ cấp thôi việc = Số năm tính trợ cấp x 1/2 tháng tiền lương bình quân 06 tháng liền kề.",
        "Trợ cấp mất việc làm = Số năm tính trợ cấp x 01 tháng tiền lương bình quân 06 tháng liền kề, nhưng ít nhất phải bằng 02 tháng tiền lương (ngay cả khi số năm tính trợ cấp sau khi trừ BHTN bằng 0 nếu đã làm đủ 12 tháng)."
      ]
    },
    {
      "stepTitle": "Xử lý thuế TNCN và thuế TNDN cho khoản trợ cấp",
      "actions": [
        "Khoản trợ cấp thôi việc, mất việc làm chi trả theo đúng mức quy định của BLLĐ được miễn thuế TNCN.",
        "Nếu công ty chi trả vượt mức luật định, phần vượt phải tính vào thu nhập chịu thuế TNCN (áp dụng khấu trừ 10% nếu chi trả sau khi chấm dứt HĐLĐ từ 2 triệu trở lên)."
      ]
    }
  ],
  "rules": [
    "Trợ cấp thôi việc = Số năm tính trợ cấp (làm tròn 0.5 hoặc 1) x 0.5 x Bình quân lương HĐLĐ 06 tháng liền kề.",
    "Trợ cấp mất việc làm = Max(2 tháng lương, Số năm tính trợ cấp x 1.0 x Bình quân lương HĐLĐ 06 tháng liền kề).",
    "Quy tắc miễn thuế TNCN: Chỉ phần chi trả đúng theo Điều 46, 47 BLLĐ 2019 được miễn thuế TNCN; phần hỗ trợ thêm (Ex-gratia) chịu thuế TNCN."
  ],
  "pitfalls": [
    "Quên tính thời gian thử việc hoặc thời gian nghỉ thai sản (không đóng BHTN) vào thời gian tính trợ cấp thôi việc cho nhân viên nghỉ việc.",
    "Nhầm rằng nhân sự đóng BHTN 100% thời gian thì khi bị cắt giảm do thay đổi cơ cấu (mất việc làm) sẽ không được hưởng trợ cấp mất việc tối thiểu 02 tháng lương.",
    "Lấy lương thực nhận (bao gồm OT, thưởng) thay vì tiền lương ghi trên HĐLĐ bình quân 06 tháng liền kề để tính trợ cấp."
  ],
  "checklist": [
    "Bảng kê chi tiết quá trình làm việc, quá trình đóng BHTN và thời gian nghỉ thai sản/không đóng BHTN.",
    "Bảng tính Trợ cấp thôi việc / Trợ cấp mất việc làm kèm quy tắc làm tròn minh bạch.",
    "Bảng phân tách phần miễn thuế TNCN và phần chịu thuế TNCN (nếu có hỗ trợ thêm).",
    "Chứng từ thanh toán hoàn tất trong vòng 14 ngày làm việc."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
