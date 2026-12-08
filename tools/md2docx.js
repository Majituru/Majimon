// tools/md2docx.js — gdd_blocks.json → "GDD & Balance/Majimon_GDD_v2.0.docx"
// Çalıştırma: NODE_PATH=<docx modülü> node md2docx.js
// Bloklar build_gdd.py tarafından üretilir; bu script içerik üretmez, yalnızca biçimler.
const fs = require("fs");
const path = require("path");
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell, WidthType, ShadingType,
  BorderStyle, HeadingLevel, AlignmentType, LevelFormat, TableOfContents, Footer, PageNumber,
  PageBreak, TableLayoutType,
} = require("docx");

const ROOT = path.resolve(__dirname, "..");
const blocks = JSON.parse(fs.readFileSync(path.join(__dirname, "gdd_blocks.json"), "utf8"));
const OUT = path.join(ROOT, "GDD & Balance", "Majimon_GDD_v2.0.docx");

const FONT = "Arial";
const MONO = "Consolas";
const CONTENT_W = 11906 - 2 * 1080; // A4 genişliği − 2 × 0.75"
const ACCENT = "1F4E79";

function runsOf(runs, opt = {}) {
  return runs.map((r) => new TextRun({
    text: r.t,
    bold: !!(r.b || opt.bold),
    font: r.c ? MONO : FONT,
    size: opt.size ? (r.c ? opt.size - 2 : opt.size) : (r.c ? 19 : undefined),
    color: opt.color || (r.c ? "7A2E0E" : undefined),
    italics: !!opt.italics,
  }));
}

function textLen(cell) {
  return cell.reduce((n, r) => n + r.t.length, 0);
}

function colWidths(rows) {
  const n = rows[0].length;
  const w = new Array(n).fill(0);
  for (const row of rows) {
    for (let i = 0; i < n; i++) {
      const L = row[i] ? textLen(row[i]) : 0;
      w[i] = Math.max(w[i], Math.min(L, 60));
    }
  }
  // Uzun metin sütunları kazansın ama kısa sütunlar ezilmesin: sqrt sönümleme + taban
  const s = w.map((x) => Math.max(Math.sqrt(Math.max(x, 1)), 2.2));
  const tot = s.reduce((a, b) => a + b, 0);
  const out = s.map((x) => Math.floor((x / tot) * CONTENT_W));
  out[out.length - 1] += CONTENT_W - out.reduce((a, b) => a + b, 0);
  return out;
}

const border = { style: BorderStyle.SINGLE, size: 4, color: "A6A6A6" };
const borders = { top: border, bottom: border, left: border, right: border };

function makeTable(rows) {
  const n = rows[0].length;
  const widths = colWidths(rows);
  const size = n >= 8 ? 14 : n >= 6 ? 16 : 18; // yarım punto
  return new Table({
    width: { size: CONTENT_W, type: WidthType.DXA },
    columnWidths: widths,
    layout: TableLayoutType.FIXED,
    rows: rows.map((row, ri) => new TableRow({
      tableHeader: ri === 0,
      cantSplit: true,
      children: widths.map((wd, ci) => new TableCell({
        width: { size: wd, type: WidthType.DXA },
        borders,
        shading: ri === 0 ? { fill: "D9E2F3", type: ShadingType.CLEAR, color: "auto" }
          : (ri % 2 === 0 ? { fill: "F7F9FC", type: ShadingType.CLEAR, color: "auto" } : undefined),
        margins: { top: 40, bottom: 40, left: 80, right: 80 },
        children: [new Paragraph({
          spacing: { before: 0, after: 0, line: 252 },
          children: runsOf(row[ci] || [{ t: "" }], { size, bold: ri === 0 }),
        })],
      })),
    })),
  });
}

const children = [];
let numInstance = 0;
let prevKind = null;
let firstPara = true;

for (let i = 0; i < blocks.length; i++) {
  const b = blocks[i];
  if (b.k === "h") {
    if (b.level === 1) {
      children.push(new Paragraph({ heading: HeadingLevel.TITLE, alignment: AlignmentType.CENTER,
        spacing: { before: 2400, after: 240 }, children: runsOf(b.runs) }));
    } else {
      const lvl = { 2: HeadingLevel.HEADING_1, 3: HeadingLevel.HEADING_2, 4: HeadingLevel.HEADING_3 }[b.level]
        || HeadingLevel.HEADING_3;
      if (b.level === 2 && prevKind !== "title-block") {
        // Her ana bölüm yeni sayfada başlar
        children.push(new Paragraph({ children: [new PageBreak()] }));
      }
      children.push(new Paragraph({ heading: lvl, children: runsOf(b.runs) }));
      prevKind = "h";
      continue;
    }
    prevKind = "title-block";
    continue;
  }
  if (b.k === "p") {
    if (firstPara && prevKind === "title-block") {
      // Kapak alt bilgisi, ardından içindekiler
      children.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 480 },
        children: runsOf(b.runs, { size: 22, color: "404040" }) }));
      children.push(new Paragraph({ children: [new PageBreak()] }));
      children.push(new Paragraph({ spacing: { after: 200 }, children: [new TextRun({ text: "İçindekiler", font: FONT, size: 32, bold: true, color: ACCENT })] }));
      children.push(new TableOfContents("İçindekiler", { hyperlink: true, headingStyleRange: "1-3" }));
      firstPara = false;
      prevKind = "toc";
      continue;
    }
    firstPara = false;
    children.push(new Paragraph({ spacing: { after: 120 }, children: runsOf(b.runs) }));
    prevKind = "p";
    continue;
  }
  if (b.k === "li") {
    if (b.ordered) {
      if (prevKind !== "li" && prevKind !== "li-ord") numInstance++;
      children.push(new Paragraph({ numbering: { reference: "num", level: b.level || 0, instance: numInstance },
        spacing: { after: 60 }, children: runsOf(b.runs) }));
      prevKind = "li-ord";
    } else {
      children.push(new Paragraph({ numbering: { reference: "bullet", level: b.level || 0 },
        spacing: { after: 60 }, children: runsOf(b.runs) }));
      prevKind = "li";
    }
    continue;
  }
  if (b.k === "table") {
    children.push(makeTable(b.rows));
    children.push(new Paragraph({ spacing: { before: 0, after: 120 }, children: [] }));
    prevKind = "table";
    continue;
  }
  if (b.k === "code") {
    const shade = { fill: "F2F2F2", type: ShadingType.CLEAR, color: "auto" };
    b.lines.forEach((ln, j) => {
      children.push(new Paragraph({
        shading: shade,
        spacing: { before: j === 0 ? 120 : 0, after: j === b.lines.length - 1 ? 160 : 0, line: 240 },
        indent: { left: 200, right: 200 },
        children: [new TextRun({ text: ln.length ? ln : " ", font: MONO, size: 16 })],
      }));
    });
    prevKind = "code";
    continue;
  }
  if (b.k === "quote") {
    children.push(new Paragraph({
      indent: { left: 400 },
      border: { left: { style: BorderStyle.SINGLE, size: 18, color: ACCENT, space: 8 } },
      spacing: { before: 120, after: 120 },
      children: runsOf(b.runs, { italics: true, color: "404040" }),
    }));
    prevKind = "quote";
    continue;
  }
  throw new Error("bilinmeyen blok: " + b.k);
}

const hstyle = (size, color, before, after) => ({
  run: { font: FONT, size, bold: true, color },
  paragraph: { spacing: { before, after }, keepNext: true, keepLines: true },
});

const doc = new Document({
  creator: "Majimon",
  title: "Majimon — Game Design Document v2.0 (Final)",
  features: { updateFields: true },
  styles: {
    default: {
      document: { run: { font: FONT, size: 20 }, paragraph: { spacing: { line: 276 } } },
      title: hstyle(44, ACCENT, 0, 240),
      heading1: hstyle(32, ACCENT, 240, 160),
      heading2: hstyle(26, "2E75B6", 280, 120),
      heading3: hstyle(22, "404040", 200, 80),
    },
  },
  numbering: {
    config: [
      { reference: "bullet", levels: [
        { level: 0, format: LevelFormat.BULLET, text: "•", alignment: AlignmentType.LEFT,
          style: { paragraph: { indent: { left: 400, hanging: 260 } } } },
        { level: 1, format: LevelFormat.BULLET, text: "–", alignment: AlignmentType.LEFT,
          style: { paragraph: { indent: { left: 800, hanging: 260 } } } },
      ] },
      { reference: "num", levels: [
        { level: 0, format: LevelFormat.DECIMAL, text: "%1.", alignment: AlignmentType.LEFT,
          style: { paragraph: { indent: { left: 400, hanging: 300 } } } },
        { level: 1, format: LevelFormat.LOWER_LETTER, text: "%2)", alignment: AlignmentType.LEFT,
          style: { paragraph: { indent: { left: 800, hanging: 300 } } } },
      ] },
    ],
  },
  sections: [{
    properties: { page: { size: { width: 11906, height: 16838 },
      margin: { top: 1080, bottom: 1080, left: 1080, right: 1080 } } },
    footers: { default: new Footer({ children: [new Paragraph({ alignment: AlignmentType.CENTER, children: [
      new TextRun({ text: "Majimon GDD v2.0 · Sayfa ", font: FONT, size: 16, color: "808080" }),
      new TextRun({ children: [PageNumber.CURRENT], font: FONT, size: 16, color: "808080" }),
      new TextRun({ text: " / ", font: FONT, size: 16, color: "808080" }),
      new TextRun({ children: [PageNumber.TOTAL_PAGES], font: FONT, size: 16, color: "808080" }),
    ] })] }) },
    children,
  }],
});

Packer.toBuffer(doc).then((buf) => {
  fs.writeFileSync(OUT, buf);
  console.log("yazildi:", OUT, buf.length, "bayt,", children.length, "öğe");
});
