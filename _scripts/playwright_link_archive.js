#!/usr/bin/env node

const fs = require("fs");
const path = require("path");
const crypto = require("crypto");

function getPlaywright() {
  return require("playwright");
}

function parseArgs(argv) {
  const args = {
    headless: false,
  };

  for (let index = 0; index < argv.length; index += 1) {
    const current = argv[index];
    if (current === "--project") {
      args.project = argv[++index];
    } else if (current === "--root-dir") {
      args.rootDir = argv[++index];
    } else if (current === "--headless") {
      args.headless = argv[++index] === "true";
    } else if (current === "--limit") {
      args.limit = Number(argv[++index]);
    } else if (current === "--browser-state-dir") {
      args.browserStateDir = argv[++index];
    } else {
      throw new Error(`Unknown argument: ${current}`);
    }
  }

  if (!args.project) {
    throw new Error("--project is required");
  }

  return args;
}

function readCatalogRows(markdown) {
  const lines = markdown.split(/\r?\n/u);
  const startIndex = lines.findIndex((line) => line.trim() === "## 链接清单");
  if (startIndex === -1) {
    throw new Error("Could not find ## 链接清单");
  }

  const rows = [];

  for (let index = startIndex + 1; index < lines.length; index += 1) {
    const line = lines[index].trim();
    if (!line) {
      continue;
    }
    if (line.startsWith("## ") && line !== "## 链接清单") {
      break;
    }
    if (!line.startsWith("|")) {
      continue;
    }

    const cells = line
      .split("|")
      .slice(1, -1)
      .map((cell) => cell.trim());

    if (cells[0] === "名称" || /^-+$/.test(cells[0])) {
      continue;
    }
    if (cells.length < 4 || !cells[0] || !cells[1]) {
      continue;
    }

    rows.push({
      name: cells[0],
      url: cells[1],
      type: cells[2] || "web",
      note: cells[3] || "",
    });
  }

  return rows;
}

function slugify(value) {
  const slug = value
    .toLowerCase()
    .replace(/[^a-z0-9\u4e00-\u9fa5]+/gu, "-")
    .replace(/^-+|-+$/gu, "")
    .slice(0, 40);

  return slug || "capture";
}

function cleanText(input) {
  return String(input || "")
    .replace(/\r/gu, "")
    .replace(/\u200b/gu, "")
    .replace(/[ \t]+\n/gu, "\n")
    .replace(/\n{3,}/gu, "\n\n")
    .trim();
}

function replaceRecentSection(markdown, entries) {
  const replacement = ["## 最近抓取", "", ...entries, ""].join("\n");

  if (markdown.includes("## 最近抓取")) {
    return markdown.replace(
      /## 最近抓取(?:\n|\r\n)[\s\S]*?(?=(?:\n|\r\n)## (?!最近抓取)|$)/u,
      replacement
    );
  }

  return `${markdown.trim()}\n\n${replacement}\n`;
}

function parseFeishuDocxId(urlString) {
  try {
    const parsed = new URL(urlString);
    const match = parsed.pathname.match(/\/docx\/([A-Za-z0-9]+)/u);
    return match ? match[1] : null;
  } catch (error) {
    return null;
  }
}

function extractAttributedText(block) {
  const textMap = block?.data?.text?.initialAttributedTexts?.text;
  if (!textMap || typeof textMap !== "object") {
    return "";
  }

  return Object.keys(textMap)
    .sort((left, right) => Number(left) - Number(right))
    .map((key) => textMap[key])
    .join("");
}

function escapePipes(value) {
  return cleanText(value).replace(/\|/gu, "\\|");
}

function collectBlockText(blockId, blockMap, seen = new Set()) {
  if (!blockId || seen.has(blockId)) {
    return "";
  }

  seen.add(blockId);
  const block = blockMap[blockId];
  if (!block || !block.data) {
    return "";
  }

  const type = block.data.type || block.block_type || "";
  const parts = [];

  if (type === "image") {
    parts.push("[图片]");
  } else {
    const ownText = extractAttributedText(block);
    if (ownText) {
      parts.push(ownText);
    }
  }

  for (const childId of block.data.children || []) {
    const childText = collectBlockText(childId, blockMap, seen);
    if (childText) {
      parts.push(childText);
    }
  }

  return cleanText(parts.join("\n"));
}

function renderTableBlock(block, blockMap) {
  const rows = block?.data?.rows_id || [];
  const columns = block?.data?.columns_id || [];
  const cellSet = block?.data?.cell_set || {};

  if (rows.length === 0 || columns.length === 0) {
    return "";
  }

  const markdownRows = rows.map((rowId) =>
    columns.map((columnId) => {
      const cellKey = `${rowId}${columnId}`;
      const cell = cellSet[cellKey];
      if (!cell?.block_id) {
        return "";
      }

      return escapePipes(collectBlockText(cell.block_id, blockMap)).replace(/\n+/gu, " / ");
    })
  );

  if (markdownRows.length === 0) {
    return "";
  }

  const header = markdownRows[0];
  const separator = header.map(() => "---");
  const body = markdownRows.slice(1);
  const lines = [
    `| ${header.join(" | ")} |`,
    `| ${separator.join(" | ")} |`,
    ...body.map((cells) => `| ${cells.join(" | ")} |`),
  ];

  return lines.join("\n");
}

function renderFeishuBlock(blockId, blockMap) {
  const block = blockMap[blockId];
  if (!block || !block.data) {
    return "";
  }

  const type = block.data.type || block.block_type || "";
  const parentId = block.data.parent_id || "";
  const parentType = blockMap[parentId]?.data?.type || "";
  const text = cleanText(extractAttributedText(block));

  if (type === "page" || type === "table_cell" || type === "grid_column") {
    return "";
  }

  if (parentType === "table_cell") {
    return "";
  }

  if (/^heading[1-6]$/u.test(type)) {
    const depth = Number(type.replace("heading", ""));
    if (!text) {
      return "";
    }
    return `${"#".repeat(depth)} ${text}`;
  }

  if (type === "text") {
    return text;
  }

  if (type === "bullet") {
    return text ? `- ${text}` : "";
  }

  if (type === "table") {
    return renderTableBlock(block, blockMap);
  }

  if (type === "image") {
    return "[图片]";
  }

  if (text) {
    return text;
  }

  return "";
}

function buildFeishuDocModel(chunks) {
  const mergedBlockMap = {};
  const mergedSequence = [];
  const seenIds = new Set();
  let metaMap = {};

  for (const chunk of chunks) {
    Object.assign(mergedBlockMap, chunk.block_map || {});
    if (chunk.meta_map && Object.keys(metaMap).length === 0) {
      metaMap = chunk.meta_map;
    }

    for (const blockId of chunk.block_sequence || []) {
      if (seenIds.has(blockId)) {
        continue;
      }
      seenIds.add(blockId);
      mergedSequence.push(blockId);
    }
  }

  return {
    blockMap: mergedBlockMap,
    blockSequence: mergedSequence,
    metaMap,
  };
}

function renderFeishuDocxDocument({ docId, sourceUrl, chunks }) {
  const { blockMap, blockSequence, metaMap } = buildFeishuDocModel(chunks);
  const title =
    metaMap?.[docId]?.title ||
    blockSequence
      .map((blockId) => cleanText(extractAttributedText(blockMap[blockId])))
      .find(Boolean) ||
    "未命名飞书文档";

  const pieces = [];
  for (const blockId of blockSequence) {
    const rendered = cleanText(renderFeishuBlock(blockId, blockMap));
    if (rendered) {
      pieces.push(rendered);
    }
  }

  const markdown = `${pieces.join("\n\n")}\n`.replace(/\n{3,}/gu, "\n\n");

  return {
    title,
    finalUrl: sourceUrl,
    markdown,
    stats: {
      chunkCount: chunks.length,
      blockCount: blockSequence.length,
    },
  };
}

async function extractPage(page) {
  return page.evaluate(() => {
    const primary = document.querySelector("main, article");
    const textSource = primary ? primary.innerText : document.body.innerText;

    return {
      title: document.title || "未命名页面",
      finalUrl: window.location.href,
      bodyText: textSource || "",
    };
  });
}

async function fetchJsonWithPage(page, url) {
  return page.evaluate(async (targetUrl) => {
    const response = await fetch(targetUrl, {
      credentials: "include",
    });
    const payload = await response.json();
    return {
      ok: response.ok,
      status: response.status,
      payload,
    };
  }, url);
}

async function fetchFeishuDocxChunks(page, docId) {
  const origin = new URL(page.url()).origin;

  function buildEndpoint(cursor) {
    const endpoint = new URL("/space/api/docx/pages/client_vars", origin);
    endpoint.searchParams.set("id", docId);
    endpoint.searchParams.set("mode", "7");
    endpoint.searchParams.set("limit", "200");
    if (cursor) {
      endpoint.searchParams.set("cursor", cursor);
    }
    return endpoint.toString();
  }

  const firstResponse = await fetchJsonWithPage(page, buildEndpoint(""));
  if (!firstResponse.ok || firstResponse.payload?.code !== 0) {
    throw new Error(
      `Failed to fetch Feishu docx content: HTTP ${firstResponse.status}`
    );
  }

  const firstChunk = firstResponse.payload.data;
  const cursors =
    Array.isArray(firstChunk.next_cursors) && firstChunk.next_cursors.length > 0
      ? firstChunk.next_cursors
      : [];
  const chunks = [firstChunk];

  for (const cursor of cursors) {
    const response = await fetchJsonWithPage(page, buildEndpoint(cursor));
    if (!response.ok || response.payload?.code !== 0) {
      throw new Error(
        `Failed to fetch Feishu docx cursor page: HTTP ${response.status}`
      );
    }
    chunks.push(response.payload.data);
  }

  return chunks;
}

async function extractFeishuDocx(page, row) {
  const docId = parseFeishuDocxId(row.url);
  if (!docId) {
    throw new Error(`Could not parse Feishu docx id from ${row.url}`);
  }

  const chunks = await fetchFeishuDocxChunks(page, docId);
  const rendered = renderFeishuDocxDocument({
    docId,
    sourceUrl: page.url(),
    chunks,
  });

  return {
    title: rendered.title,
    finalUrl: rendered.finalUrl,
    bodyText: rendered.markdown,
    docStats: rendered.stats,
  };
}

function renderMarkdown({
  project,
  row,
  captureDate,
  captureIso,
  title,
  finalUrl,
  bodyText,
  docStats,
}) {
  const statsLines =
    docStats && Number.isFinite(docStats.blockCount)
      ? [
          `- 文档分片数：${docStats.chunkCount}`,
          `- 文档块数：${docStats.blockCount}`,
        ]
      : [];

  return `---
type: reference-note
title: ${title}
aliases: []
tags:
  - status/draft
  - source/web
status: draft
created: ${captureDate}
updated: ${captureDate}
project: ${project}
area:
team:
owner:
source_type: ${row.type}
source_url: ${row.url}
source_title: ${row.name}
captured_at: ${captureIso}
related:
  -
confidentiality: internal
summary:
---

# ${title}

## 抓取信息

- 来源名称：${row.name}
- 来源链接：${finalUrl}
- 抓取时间：${captureIso}
- 链接类型：${row.type}
- 备注：${row.note}
${statsLines.join("\n")}

## 页面摘录

${bodyText}

## 我的摘要

## 后续处理

- 如果只是导航资料，保留在 \`06_References/摘录/\`
- 如果有明确结论，迁移到 \`04_Docs/\`、\`02_Meetings/\` 或 \`03_Decisions/\`
- 如果有跨项目复用价值，提炼到 \`30_Knowledge/\`
`;
}

async function captureRow(context, row) {
  const page = await context.newPage();
  try {
    await page.goto(row.url, {
      waitUntil: "domcontentloaded",
      timeout: 60000,
    });

    const feishuDocxId = row.type === "feishu" ? parseFeishuDocxId(row.url) : null;
    if (feishuDocxId) {
      return await extractFeishuDocx(page, row);
    }

    return await extractPage(page);
  } finally {
    await page.close();
  }
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  const rootDir = args.rootDir || path.resolve(__dirname, "..");
  const projectDir = path.join(rootDir, "10_Projects", args.project, "06_References");
  const catalogPath = path.join(projectDir, "内部系统链接.md");
  const captureDir = path.join(projectDir, "摘录");
  const browserStateDir =
    args.browserStateDir || path.join(rootDir, ".tmp", "playwright-link-archive");

  if (!fs.existsSync(catalogPath)) {
    throw new Error(`Catalog file not found: ${catalogPath}`);
  }

  const originalCatalog = fs.readFileSync(catalogPath, "utf8");
  const rows = readCatalogRows(originalCatalog);
  if (rows.length === 0) {
    throw new Error("No valid catalog rows found");
  }

  fs.mkdirSync(captureDir, { recursive: true });
  fs.mkdirSync(browserStateDir, { recursive: true });

  const { chromium } = getPlaywright();
  const context = await chromium.launchPersistentContext(browserStateDir, {
    headless: args.headless,
  });

  try {
    const targets = Number.isFinite(args.limit) ? rows.slice(0, args.limit) : rows;
    const recentEntries = [];

    for (const row of targets) {
      const extracted = await captureRow(context, row);
      const now = new Date();
      const captureDate = now.toISOString().slice(0, 10);
      const captureIso = now.toISOString();
      const cleanedBody =
        row.type === "feishu" && parseFeishuDocxId(row.url)
          ? cleanText(extracted.bodyText)
          : cleanText(extracted.bodyText).slice(0, 12000);
      const hash = crypto
        .createHash("sha1")
        .update(`${row.url}|${captureIso}`)
        .digest("hex")
        .slice(0, 6);
      const fileName = `${captureDate}-${slugify(row.name)}-${hash}.md`;
      const outputPath = path.join(captureDir, fileName);
      const markdown = renderMarkdown({
        project: args.project,
        row,
        captureDate,
        captureIso,
        title: extracted.title,
        finalUrl: extracted.finalUrl,
        bodyText: cleanedBody,
        docStats: extracted.docStats,
      });

      fs.writeFileSync(outputPath, markdown, "utf8");
      recentEntries.push(`- [${row.name}](摘录/${fileName}) - ${captureDate}`);
    }

    const updatedCatalog = replaceRecentSection(
      originalCatalog,
      recentEntries.length > 0 ? recentEntries : ["- 暂无"]
    );
    fs.writeFileSync(catalogPath, updatedCatalog, "utf8");
  } finally {
    await context.close();
  }
}

module.exports = {
  parseArgs,
  readCatalogRows,
  slugify,
  cleanText,
  replaceRecentSection,
  parseFeishuDocxId,
  extractAttributedText,
  renderTableBlock,
  renderFeishuDocxDocument,
  renderMarkdown,
};

if (require.main === module) {
  main().catch((error) => {
    console.error(error.message);
    process.exit(1);
  });
}
