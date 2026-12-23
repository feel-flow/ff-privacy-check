#!/usr/bin/env bash
# 対象ソースの 1 行を、値を伏せた形でだけ表示する（privacy-check の全 pattern が使う唯一の再表示経路）。
#
#   bash safe-excerpt.sh <path> <行番号>
#
# 出力は `path:行番号: <伏せた行>`。文字列リテラル（引用符・バッククォート）・メールアドレス・2 桁以上の
# 数字・`=` / `:` の後ろの値・ASCII 以外の文字の並び（日本語の氏名・住所など）は長さによらず伏せ、構造（識別子・記号）だけを残す。秘密のキー名に続く値も
# 伏せる。エスケープ（`\`）を含む行・伏せた後に閉じていない引用符が残る行・長すぎる行は安全に伏せられる
# と言い切れないので、本文を出さず `path:行番号` だけへ退化する。`.env*` の中身は読まない。
set -u

if [ "$#" -ne 2 ]; then
  echo "usage: safe-excerpt.sh <path> <行番号>" >&2
  exit 2
fi
path="$1"
line_no="$2"
case "$line_no" in
  '' | *[!0-9]* | 0) echo "行番号は 1 以上の整数で指定する: $line_no" >&2; exit 2 ;;
esac
case "$(basename -- "$path")" in
  .env*) echo "${path}:${line_no}: （.env の中身は表示しません）"; exit 0 ;;
esac
if [ ! -f "$path" ] || [ ! -r "$path" ]; then
  echo "読み取れないファイルです: $path" >&2
  exit 2
fi

# `-` で始まるパスを sed がオプションと読まないよう、相対パスは ./ を付けて渡す。
case "$path" in
  /*) source_path="$path" ;;
  *) source_path="./$path" ;;
esac
line="$(LC_ALL=C sed -n "${line_no}p" "$source_path")" || { echo "読み取れないファイルです: $path" >&2; exit 2; }

# 伏せ方の規則。1 段目で秘密のキー名に続く値と文字列リテラルを伏せ、閉じていない引用符が残らないことを
# 確かめてから、2 段目で `=` / `:` の後ろの値（次の空白まで）・メール・数字を含む語・24 文字以上の語・ASCII 以外の
# 文字の並びを伏せる。値の規則を先に当て、後の置換が値の途中で区切りを作らないようにする。

literal_program() {
  cat <<'SED'
s/((password|passwd|pwd|secret|token|api[_-]?key|apikey|authorization|cookie|private[_-]?key|client[_-]?secret)[A-Za-z0-9_]*["']?[[:space:]]*[:=][[:space:]]*)("[^"]*"|'[^']*'|[^,;]+)/\1<redacted>/Ig
s/"[^"]*"/<str>/g
s/'[^']*'/<str>/g
s/`[^`]*`/<str>/g
SED
}
value_program() {
  cat <<'SED'
s/([:=][[:space:]]*)[^[:space:]]+/\1<val>/g
s/[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+/<email>/g
s/[A-Za-z0-9_.+\/=-]*[0-9][A-Za-z0-9_.+\/=-]*/<tok>/g
s/[A-Za-z0-9_+\/=-]{24,}/<tok>/g
s/[^[:print:][:space:]]+/<text>/g
SED
}

degrade() {
  echo "${path}:${line_no}: （安全に伏せられないため本文を省略。位置だけを記録する）"
  exit 0
}

# エスケープの解釈を誤ると引用の境界がずれて値が漏れるので、エスケープを含む行は本文を出さない。
case "$line" in
  *\\*) degrade ;;
esac
[ "${#line}" -le 400 ] || degrade
# 複数行にまたがる文字列（テンプレート文字列・三重引用符）の途中の行は、1 行だけでは文字列の中だと分からない。
# 先頭から対象行の手前までの区切りの数が奇数なら文字列の中とみなし、本文を出さない。
if [ "$line_no" -gt 1 ]; then
  before="$(LC_ALL=C sed -n "1,$((line_no - 1))p" "$source_path")" || degrade
  ticks="$(printf '%s' "$before" | LC_ALL=C tr -cd '`' | LC_ALL=C wc -c | tr -d ' ')"
  triple_double="$(printf '%s\n' "$before" | LC_ALL=C grep -o '"""' | LC_ALL=C wc -l | tr -d ' ')"
  triple_single="$(printf '%s\n' "$before" | LC_ALL=C grep -o "'''" | LC_ALL=C wc -l | tr -d ' ')"
  if [ $((ticks % 2)) -ne 0 ] || [ $((triple_double % 2)) -ne 0 ] || [ $((triple_single % 2)) -ne 0 ]; then degrade; fi
fi

masked="$(printf '%s\n' "$line" | LC_ALL=C sed -E -f <(literal_program))" || degrade
# 引用符が残るのは、閉じていない文字列（行をまたぐ値など）があるとき。値の境界が分からないので出さない。
case "$masked" in
  *\"* | *\'* | *\`*) degrade ;;
esac
masked="$(printf '%s\n' "$masked" | LC_ALL=C sed -E -f <(value_program))" || degrade
printf '%s:%s: %s\n' "$path" "$line_no" "$masked"
