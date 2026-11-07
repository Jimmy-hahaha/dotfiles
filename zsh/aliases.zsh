# ==========================================
# ls / tree 等 → eza
# 说明：exa 已停止维护，系统里的 /usr/sbin/exa 实际是指向 eza 的软链接，
#       所以这里直接调用 eza，效果与 exa 完全一致。
# ==========================================

# ---- ls 系列 ----
# --group-directories-first  目录排在文件前面
# --git                      长格式下显示 git 状态列（不在 git 仓库里会自动省略）
# --time-style=long-iso      时间用 YYYY-MM-DD HH:MM，比默认更整齐
alias ls='eza --group-directories-first'
alias l='eza -l --group-directories-first'
alias ll='eza -l --group-directories-first --git --time-style=long-iso'
alias la='eza -la --group-directories-first --git --time-style=long-iso'
alias l.='eza -ld .*'                          # 只看隐藏文件
alias lg='eza -l --git --git-ignore'           # 只看被 git 跟踪的文件
alias lsd='eza -D --group-directories-first'   # 只列目录

# ---- tree 系列 ----
# 参数与 tree 基本兼容：-L 深度、-a 显示隐藏、-d 只列目录、-I 忽略模式
alias tree='eza --tree'
alias lt='eza --tree -L 2'
alias ltree='eza --tree -L 3 --git-ignore'     # 自动跳过 .gitignore 里的文件

# 临时想用原生 ls 时用 \ls（反斜杠可绕过别名）
