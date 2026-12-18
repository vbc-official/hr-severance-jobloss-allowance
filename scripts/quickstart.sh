#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="064"
SKILL_SLUG="hr-severance-jobloss-allowance"
REPO_URL="https://github.com/vbc-official/hr-severance-jobloss-allowance.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Lý do chấm dứt HĐLĐ" "Thôi việc thông thường (Điều 34 khoản 1,2,3,4,6,7,9,10; Điều 35; Điều 36) hay Mất việc làm (Điều 34 khoản 11 - cơ cấu, kinh tế, sáp nhập)."
  printf '  - %s: %s\n' "Tổng thời gian làm việc thực tế" "Từ ngày bắt đầu làm việc (gồm cả thử việc, học nghề nếu có, các HĐLĐ nối tiếp) đến ngày chấm dứt."
  printf '  - %s: %s\n' "Tổng thời gian đã đóng BHTN và đã chi trả trợ cấp" "Số tháng đã tham gia BHTN (từ 01/01/2009 trở đi, trừ các giai đoạn miễn đóng BHTN như nghỉ thai sản, nghỉ ốm từ 14 ngày trở lên trong tháng, nghỉ không lương từ 14 ngày trở lên)."
  printf '  - %s: %s\n' "Bình quân tiền lương 06 tháng liền kề" "Tiền lương theo HĐLĐ bình quân của 06 tháng liền kề trước khi NLĐ thôi việc hoặc mất việc làm."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Bảng kê chi tiết quá trình làm việc, quá trình đóng BHTN và thời gian nghỉ thai sản/không đóng BHTN."
  printf '%s\n' "2. [ ] Bảng tính Trợ cấp thôi việc / Trợ cấp mất việc làm kèm quy tắc làm tròn minh bạch."
  printf '%s\n' "3. [ ] Bảng phân tách phần miễn thuế TNCN và phần chịu thuế TNCN (nếu có hỗ trợ thêm)."
  printf '%s\n' "4. [ ] Chứng từ thanh toán hoàn tất trong vòng 14 ngày làm việc."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Kiểm tra điều kiện hưởng Trợ cấp thôi việc hoặc Mất việc làm"
  printf '   - %s\n' "Điều kiện chung: NLĐ đã làm việc thường xuyên cho NSDLĐ từ đủ 12 tháng trở lên."
  printf '   - %s\n' "Loại trừ trường hợp KHÔNG được hưởng trợ cấp thôi việc: NLĐ bị sa thải theo Điều 125; NLĐ đơn phương chấm dứt trái luật; NLĐ đủ điều kiện hưởng lương hưu (đã có quy định riêng); NLĐ nước ngoài bị trục xuất."
  printf '%s\n' "2. Tính Thời gian làm việc để tính trợ cấp"
  printf '   - %s\n' "Công thức: Thời gian tính trợ cấp = Tổng thời gian đã làm việc thực tế - Thời gian đã tham gia BHTN - Thời gian làm việc đã được NSDLĐ chi trả trợ cấp thôi việc/mất việc trước đó."
  printf '   - %s\n' "Kiểm tra kỹ các tháng NLĐ nghỉ thai sản, nghỉ ốm hưởng BHXH không đóng BHTN: theo Nghị định 145/2020/NĐ-CP, thời gian nghỉ hưởng chế độ BHXH vẫn được cộng vào tổng thời gian làm việc và KHÔNG bị trừ (vì không đóng BHTN)."
  printf '%s\n' "3. Áp dụng quy tắc làm tròn năm"
  printf '   - %s\n' "Thời gian tính trợ cấp có lẻ từ đủ 01 tháng đến dưới 06 tháng được tính bằng 1/2 năm (0.5 năm)."
  printf '   - %s\n' "Thời gian tính trợ cấp có lẻ từ đủ 06 tháng trở lên được tính bằng 01 năm."
  printf '%s\n' "4. Tính số tiền trợ cấp và kiểm tra mức sàn mất việc làm"
  printf '   - %s\n' "Trợ cấp thôi việc = Số năm tính trợ cấp x 1/2 tháng tiền lương bình quân 06 tháng liền kề."
  printf '   - %s\n' "Trợ cấp mất việc làm = Số năm tính trợ cấp x 01 tháng tiền lương bình quân 06 tháng liền kề, nhưng ít nhất phải bằng 02 tháng tiền lương (ngay cả khi số năm tính trợ cấp sau khi trừ BHTN bằng 0 nếu đã làm đủ 12 tháng)."
  printf '%s\n' "5. Xử lý thuế TNCN và thuế TNDN cho khoản trợ cấp"
  printf '   - %s\n' "Khoản trợ cấp thôi việc, mất việc làm chi trả theo đúng mức quy định của BLLĐ được miễn thuế TNCN."
  printf '   - %s\n' "Nếu công ty chi trả vượt mức luật định, phần vượt phải tính vào thu nhập chịu thuế TNCN (áp dụng khấu trừ 10% nếu chi trả sau khi chấm dứt HĐLĐ từ 2 triệu trở lên)."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Trợ cấp thôi việc = Số năm tính trợ cấp (làm tròn 0.5 hoặc 1) x 0.5 x Bình quân lương HĐLĐ 06 tháng liền kề."
  printf '  * %s\n' "Trợ cấp mất việc làm = Max(2 tháng lương, Số năm tính trợ cấp x 1.0 x Bình quân lương HĐLĐ 06 tháng liền kề)."
  printf '  * %s\n' "Quy tắc miễn thuế TNCN: Chỉ phần chi trả đúng theo Điều 46, 47 BLLĐ 2019 được miễn thuế TNCN; phần hỗ trợ thêm (Ex-gratia) chịu thuế TNCN."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
