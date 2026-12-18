import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
