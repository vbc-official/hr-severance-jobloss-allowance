<#
.SYNOPSIS
PowerShell runner for standalone skill repository hr-severance-jobloss-allowance.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/hr-severance-jobloss-allowance'
)

$ErrorActionPreference = 'Stop'
$SkillId = '064'
$SkillSlug = 'hr-severance-jobloss-allowance'
$RepoUrl = 'https://github.com/vbc-official/hr-severance-jobloss-allowance.git'

$RequiredInputs = @(
    @{ Field = 'Lý do chấm dứt HĐLĐ'; Detail = 'Thôi việc thông thường (Điều 34 khoản 1,2,3,4,6,7,9,10; Điều 35; Điều 36) hay Mất việc làm (Điều 34 khoản 11 - cơ cấu, kinh tế, sáp nhập).' },
    @{ Field = 'Tổng thời gian làm việc thực tế'; Detail = 'Từ ngày bắt đầu làm việc (gồm cả thử việc, học nghề nếu có, các HĐLĐ nối tiếp) đến ngày chấm dứt.' },
    @{ Field = 'Tổng thời gian đã đóng BHTN và đã chi trả trợ cấp'; Detail = 'Số tháng đã tham gia BHTN (từ 01/01/2009 trở đi, trừ các giai đoạn miễn đóng BHTN như nghỉ thai sản, nghỉ ốm từ 14 ngày trở lên trong tháng, nghỉ không lương từ 14 ngày trở lên).' },
    @{ Field = 'Bình quân tiền lương 06 tháng liền kề'; Detail = 'Tiền lương theo HĐLĐ bình quân của 06 tháng liền kề trước khi NLĐ thôi việc hoặc mất việc làm.' }
)
$Checklist = @(
    'Bảng kê chi tiết quá trình làm việc, quá trình đóng BHTN và thời gian nghỉ thai sản/không đóng BHTN.',
    'Bảng tính Trợ cấp thôi việc / Trợ cấp mất việc làm kèm quy tắc làm tròn minh bạch.',
    'Bảng phân tách phần miễn thuế TNCN và phần chịu thuế TNCN (nếu có hỗ trợ thêm).',
    'Chứng từ thanh toán hoàn tất trong vòng 14 ngày làm việc.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Tính Trợ cấp thôi việc và Trợ cấp mất việc làm chính xác'
            Category = 'Nhân sự, Lao động, Lương & BHXH 2026'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
