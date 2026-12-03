import pathlib
import json
import re


def main():
    in_bookmarks = pathlib.Path(
        "/var/www/html/eclipse.oxfordfun.com/bm.org"
    ).read_text()
    regex1 = re.compile(r"\* (.*)")
    regex2 = re.compile(r"- \[\[(.*)\]\[(.*)\]\]")
    heading = ""
    out = []
    for bookmark in in_bookmarks.split("\n"):
        m = regex1.match(bookmark)
        if m:
            heading = m.group(1)
        m = regex2.match(bookmark)
        if not m:
            continue
        link = m.group(1)
        title = m.group(2)
        if heading == "Risky clicks":
            continue
        out.append(
            {"Title": title, "URL": link, "Placement": "menu", "Folder": heading}
        )

    out = json.dumps(out)
    out = out.replace("},", "},\n")
    out = out.replace('{"', '            {"')
    print(out)


if __name__ == "__main__":
    main()
