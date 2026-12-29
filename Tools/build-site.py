#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Copies site/public to dist/site and fills in the links that depend on the
repository in zelamac.conf. Until it is set, the button says "Em breve"."""
import re, shutil
from pathlib import Path
root = Path(__file__).resolve().parent.parent
repo = re.search(r"^repository=(\S*)", (root / "zelamac.conf").read_text(), re.M)[1]
out = root / "dist/site"
shutil.rmtree(out, ignore_errors=True)
shutil.copytree(root / "site/public", out)
page = out / "index.html"
download = (f'<a class="botao" href="https://github.com/{repo}/releases/latest/download/ZelaMac.dmg">Baixar grátis</a>'
            if repo else '<span class="botao">Em breve</span>')
source = f'<a href="https://github.com/{repo}">Código-fonte</a>.' if repo else ""
page.write_text(page.read_text().replace("{{DOWNLOAD}}", download).replace("{{SOURCE}}", source))
assert "{{" not in page.read_text()
print(out)
