import re, pathlib, markdown

base = pathlib.Path(r"C:/Users/LENOVN/Desktop/Lessons/数字逻辑设计/题库解析")
sol = base / "solutions"
chapters = [
    ("ch01_数制.md", 1, "数制"),
    ("ch02_逻辑代数.md", 2, "逻辑代数基础"),
    ("ch03_门电路.md", 3, "门电路"),
    ("ch04_组合逻辑.md", 4, "组合逻辑电路"),
    ("ch05_触发器.md", 5, "触发器"),
    ("ch06_时序逻辑.md", 6, "时序逻辑电路"),
    ("ch07_存储器.md", 7, "半导体存储器"),
    ("ch10_脉冲产生.md", 10, "脉冲的产生"),
    ("ch11_ADDA.md", 11, "数模与模数转换"),
]

front = (base / "frontmatter.md").read_text(encoding="utf-8")
# Remove the old manual TOC block
front = re.sub(r"## 目录.*?\n---\n", "", front, flags=re.S)

parts = [front.rstrip(), ""]
toc = ["## 目录", ""]
for fn, num, title in chapters:
    text = (sol / fn).read_text(encoding="utf-8")
    # Normalize the first level-1 heading
    text = re.sub(r"^#\s+.*$", f"# 第 {num} 章 {title}", text, count=1, flags=re.M)
    anchor = f"ch{num}"
    # insert anchor before heading
    text = re.sub(r"^#\s+", f'<a id="{anchor}"></a>\n# ', text, count=1, flags=re.M)
    toc.append(f"- [第 {num} 章 {title}](#{anchor})")
    parts.append(text.rstrip())
    parts.append("\n---\n")

toc.append("")
parts.insert(1, "\n".join(toc))
merged = "\n\n".join(parts)
(base / "数字电路题库解析.md").write_text(merged, encoding="utf-8")
print("merged chars:", len(merged))

# Protect math before markdown conversion
math_store = {}
def stash(m):
    key = f"@@MATH{len(math_store)}@@"
    math_store[key] = m.group(0)
    return key
md2 = re.sub(r"\$\$.*?\$\$|\$[^$\n]+\$", stash, merged, flags=re.S)
html_body = markdown.markdown(md2, extensions=["tables", "fenced_code", "sane_lists"])
for k, v in math_store.items():
    # Escape HTML-significant characters so the browser does not parse
    # inequalities like "<f_2" as tags before MathJax sees them.
    v = v.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
    html_body = html_body.replace(k, v)

css = """
:root { color-scheme: light; }
body { max-width: 980px; margin: 0 auto; padding: 32px 24px 80px; background: #fff; color: #111; font-family: "Noto Serif SC", "Source Han Serif SC", "Songti SC", "SimSun", serif; line-height: 1.75; font-size: 15px; overflow-x: hidden; }
h1, h2, h3, h4 { font-family: "Noto Sans SC", "Microsoft YaHei", sans-serif; line-height: 1.35; }
h1 { font-size: 1.7em; margin-top: 2.2em; border-bottom: 2px solid #888; padding-bottom: .3em; page-break-before: always; }
h1:first-of-type { page-break-before: avoid; }
h2 { font-size: 1.35em; margin-top: 1.8em; border-left: 4px solid #666; padding-left: .5em; }
h3 { font-size: 1.12em; margin-top: 1.4em; }
p { margin: .6em 0; }
table { border-collapse: collapse; width: 100%; max-width: 100%; margin: 1em 0; font-size: .94em; }
th, td { border: 1px solid #999; padding: 4px 7px; text-align: center; vertical-align: middle; overflow-wrap: anywhere; word-break: break-word; }
th { background: #eee; }
code, pre { font-family: "Cascadia Code", Consolas, monospace; }
code { background: #eee; padding: 1px 4px; border-radius: 3px; }
pre { background: #f4f4f4; padding: 12px; overflow-x: auto; border-radius: 6px; line-height: 1.45; }
blockquote { border-left: 4px solid #999; margin: 1em 0; padding: .2em 1em; color: #444; background: #f6f6f6; }
hr { border: none; border-top: 1px solid #aaa; margin: 2em 0; }
mjx-container { max-width: 100%; overflow-x: auto; }
mjx-container svg { max-width: 100%; height: auto; }
@media print { @page { size: A4; margin: 16mm 14mm; } body { max-width: none; padding: 0; font-size: 11.5pt; background: #fff; color: #000; } h1 { page-break-before: always; } h1:first-of-type { page-break-before: avoid; } a { color: inherit; text-decoration: none; } pre { white-space: pre-wrap !important; overflow: visible !important; font-size: 9pt; line-height: 1.3; }
  mjx-container { overflow: visible !important; } table, blockquote { page-break-inside: avoid; } }
"""
html = f"""<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>数字电子技术试题汇编 · 完整解析</title>
<script>
MathJax = {{tex: {{inlineMath: [['$','$'],['\\\\(','\\\\)']], displayMath: [['$$','$$'],['\\\\[','\\\\]']]}}, svg: {{fontCache: 'global'}}}};
</script>
<script src="https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-svg.js"></script>
<style>{css}</style>
</head>
<body>
{html_body}
</body>
</html>
"""
(base / "数字电路题库解析.html").write_text(html, encoding="utf-8")
print("html chars:", len(html))
