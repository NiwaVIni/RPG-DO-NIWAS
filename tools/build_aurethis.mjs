import fs from "node:fs";
import path from "node:path";

const root = path.resolve("RPG do Niwa", "Cronicas de Aurethis");
const dataDir = path.join(root, "data");
const readJson = name => JSON.parse(fs.readFileSync(path.join(dataDir, name), "utf8"));
const writeJson = (name, value) => fs.writeFileSync(path.join(dataDir, name), JSON.stringify(value, null, 2) + "\n", "utf8");

const classSpecs = [
  ["Guerreiro", [150, 20, 18, 16, 8, 10, 12, 10], [28, 2, 3.2, 2.6, 1, 1.6, 1.3, 1.2]],
  ["Ladino", [110, 25, 15, 10, 8, 9, 18, 14], [20, 2.2, 2.6, 1.6, 1, 1.4, 2.6, 1.8]],
  ["Mago", [80, 50, 8, 7, 20, 14, 11, 12], [14, 5.5, 1.2, 1.1, 3.6, 2.2, 1.4, 1.5]],
  ["Clérigo", [95, 45, 9, 10, 16, 18, 9, 14], [16, 5, 1.3, 1.5, 2.8, 3, 1.1, 1.7]],
  ["Tanque", [170, 15, 12, 22, 6, 16, 7, 9], [32, 1.6, 2.2, 3.8, 0.8, 2.6, 0.8, 1.1]],
  ["Monge", [120, 22, 17, 13, 9, 11, 17, 11], [22, 2, 3, 2, 1.2, 1.7, 2.4, 1.4]],
  ["Invocador", [85, 55, 7, 8, 19, 13, 10, 13], [15, 6, 1, 1.2, 3.4, 2, 1.2, 1.6]],
  ["Bardo", [100, 38, 10, 11, 13, 13, 13, 17], [17, 4, 1.5, 1.6, 2.2, 2.1, 1.7, 2.2]]
];

const heroes = [
  ["Kael", 1, "Espada longa", "Físico", "Actor1", 0], ["Brenna", 1, "Machado duplo", "Físico", "Actor2", 0],
  ["Sable", 2, "Adagas gêmeas", "Físico/Veneno", "Actor3", 0], ["Rook", 2, "Arco", "Físico", "Actor3", 1],
  ["Ondina", 3, "Cajado", "Água/Gelo", "Actor1", 1], ["Pyrrhus", 3, "Grimório", "Fogo", "Actor1", 2],
  ["Wren", 4, "Cajado sagrado", "Luz/Cura", "Actor2", 1], ["Tobias", 4, "Martelo sagrado", "Luz/Cura", "Actor2", 2],
  ["Garrik", 5, "Escudo e maça", "Terra", "Actor1", 3], ["Ymira", 5, "Lança e escudo", "Terra", "Actor2", 3],
  ["Fenn", 6, "Punhos", "Vento", "Actor3", 2], ["Kiri", 6, "Chicote-lâmina", "Vento", "Actor3", 3],
  ["Orin", 7, "Totem", "Elemental", "Actor1", 4], ["Sela", 7, "Cristal", "Elemental", "Actor2", 4],
  ["Vex", 8, "Alaúde", "Som/Status", "Actor3", 4], ["Nyla", 8, "Flauta", "Som/Status", "Actor3", 5]
];

const classIdByRole = new Map([["Guerreiro", 1], ["Ladino", 2], ["Mago", 3], ["Clériga", 4], ["Clérigo", 4], ["Tanque", 5], ["Monge", 6], ["Invocador", 7], ["Invocadora", 7], ["Bardo/Suporte", 8]]);
const markdown = fs.readFileSync(path.resolve("RPG do Niwa", "Descricoes_Habilidades.md"), "utf8");
const headings = [...markdown.matchAll(/^## ([^(]+) \(([^)]+)\)$/gm)];
const skillRows = [];
for (let index = 0; index < headings.length; index++) {
  const match = headings[index];
  const heroName = match[1].trim();
  const section = markdown.slice(match.index, headings[index + 1]?.index ?? markdown.length);
  for (const row of section.matchAll(/^\| ([^|]+) \| ([^|]+) \|$/gm)) {
    if (row[1].trim() === "Nome") continue;
    skillRows.push({ heroName, name: row[1].trim(), description: row[2].trim() });
  }
}

const classes = readJson("Classes.json");
for (let i = 0; i < classSpecs.length; i++) {
  const [name, base, growth] = classSpecs[i];
  const id = i + 1;
  const entry = classes[id] ?? { id, expParams: [30, 20, 30, 30], learnings: [], note: "", traits: [] };
  entry.id = id;
  entry.name = name;
  entry.note = `<AurethisRole:${name}>`;
  entry.learnings = [];
  entry.params = base.map((value, stat) => Array.from({ length: 100 }, (_, level) => Math.round(value + growth[stat] * Math.max(0, level - 1))));
  classes[id] = entry;
}
writeJson("Classes.json", classes);

const actors = readJson("Actors.json");
while (actors.length < 17) actors.push(null);
for (let i = 0; i < heroes.length; i++) {
  const [name, classId, weapon, element, faceName, faceIndex] = heroes[i];
  const id = i + 1;
  const battlerName = `Actor${Math.floor(i / 8) + 1}_${(i % 8) + 1}`;
  actors[id] = {
    id, battlerName, characterIndex: faceIndex, characterName: faceName, classId,
    equips: [0, 0, 0, 0, 0], faceIndex, faceName, traits: [], initialLevel: 1,
    maxLevel: 99, name, nickname: classSpecs[classId - 1][0], note: `<Arma:${weapon}>\n<Elemento:${element}>\n<BPTree:${name}>`,
    profile: `${name} — ${classSpecs[classId - 1][0]}. Arma: ${weapon}. Elemento: ${element}.`
  };
}
writeJson("Actors.json", actors);

const skills = readJson("Skills.json");
const previousAurethisSkill = skills.findIndex(skill => skill?.note?.includes("AurethisBP"));
if (previousAurethisSkill >= 0) skills.splice(previousAurethisSkill);
const firstSkillId = skills.length;
const heroSkillIds = new Map();
for (const row of skillRows) {
  const id = skills.length;
  const actor = heroes.find(hero => hero[0] === row.heroName);
  const classId = actor?.[1] ?? 1;
  const tier = heroSkillIds.get(row.heroName)?.length ?? 0;
  const mpCost = tier < 4 ? 0 : tier < 8 ? 5 : tier < 12 ? 0 : tier < 16 ? 12 : 24;
  skills.push({
    id, animationId: 0, damage: { critical: true, elementId: 0, formula: "a.atk * 2 - b.def", type: 1, variance: 20 },
    description: row.description, effects: [], hitType: 1, iconIndex: 0, message1: "", message2: "", mpCost,
    name: row.name, note: `<AurethisBP:${row.heroName}>\n<Tier:${tier < 4 ? 1 : tier < 8 ? 2 : tier < 12 ? 3 : tier < 16 ? 4 : 5}>`,
    occasion: 1, repeats: 1, requiredWtypeId1: 0, requiredWtypeId2: 0, scope: 1, speed: 0, stypeId: 2,
    successRate: 100, tpCost: 0, tpGain: 0
  });
  if (!heroSkillIds.has(row.heroName)) heroSkillIds.set(row.heroName, []);
  heroSkillIds.get(row.heroName).push(id);
  if (classId && tier === 4) classes[classId].learnings.push({ level: 1, note: `<BP Starter:${row.heroName}>`, skillId: id });
}
writeJson("Skills.json", skills);
writeJson("Classes.json", classes);

const system = readJson("System.json");
system.gameTitle = "Crônicas de Aurethis";
system.locale = "pt_BR";
system.battleSystem = 1;
system.partyMembers = [1, 7, 9];
system.startMapId = 1;
system.startX = 10;
system.startY = 10;
system.currencyUnit = "Auréos";
system.elements = ["", "Físico", "Fogo", "Gelo", "Raio", "Água", "Terra", "Vento", "Luz", "Trevas", "Som"];
system.skillTypes = ["", "Magia", "Técnicas BP"];
system.variables[21] = "BP do Grupo";
system.variables[22] = "Nível Médio do Grupo";
system.switches[21] = "Introdução concluída";
system.terms.basic = ["Nível", "Nv", "HP", "HP", "MP", "MP", "TP", "TP", "EXP", "EXP"];
system.terms.commands = ["Lutar", "Fugir", "Atacar", "Defender", "Item", "Habilidade", "Equipar", "Status", "Grupo", "Salvar", "Sair do Jogo", "Opções", "Arma", "Armadura", "Item-chave", "Equipar", "Otimizar", "Remover", "Novo Jogo", "Continuar", null, "Tela Inicial", "Cancelar", null, "Comprar", "Vender"];
writeJson("System.json", system);

const map = readJson("Map001.json");
map.displayName = "Vale de Sonhar — Praia";
map.note = "<AurethisRegion:Vale de Sonhar>";
map.events ??= [null];
map.events[1] = {
  id: 1, name: "Abertura — Névoa", note: "", x: 11, y: 10,
  pages: [{ conditions: { actorId: 1, actorValid: false, itemId: 1, itemValid: false, selfSwitchCh: "A", selfSwitchValid: false, switch1Id: 1, switch1Valid: false, switch2Id: 1, switch2Valid: false, variableId: 1, variableValid: false, variableValue: 0 }, directionFix: false, image: { characterIndex: 0, characterName: "Actor1", direction: 2, pattern: 0, tileId: 0 }, list: [
    { code: 101, indent: 0, parameters: ["Actor1", 0, 0, 2] },
    { code: 401, indent: 0, parameters: ["Kael: Essa neblina não é normal. Ontem à noite o vale inteiro parecia... duplicado."] },
    { code: 101, indent: 0, parameters: ["Actor2", 1, 0, 2] },
    { code: 401, indent: 0, parameters: ["Wren: Duplicado como assim?"] },
    { code: 101, indent: 0, parameters: ["Actor1", 0, 0, 2] },
    { code: 401, indent: 0, parameters: ["Kael: Como se eu tivesse visto a mesma vila, mas com quinze anos de diferença."] },
    { code: 401, indent: 0, parameters: ["Objetivo: investigar a névoa na entrada da vila."] },
    { code: 121, indent: 0, parameters: [21, 21, 0] }, { code: 0, indent: 0, parameters: [] }
  ], moveFrequency: 3, moveRoute: { list: [{ code: 0, parameters: [] }], repeat: true, skippable: false, wait: false }, moveSpeed: 3, moveType: 0, priorityType: 1, stepAnime: false, through: false, trigger: 0, walkAnime: true }]
};
writeJson("Map001.json", map);

const enemies = readJson("Enemies.json");
const demoWeaknesses = new Map([[1, 2], [2, 7], [3, 3], [4, 5], [5, 8], [11, 2]]);
for (const [id, elementId] of demoWeaknesses) {
  const enemy = enemies[id];
  if (!enemy) continue;
  enemy.note = `${(enemy.note || "").replace(/\n?<AurethisShield:\s*\d+>/gi, "")}\n<AurethisShield: ${id === 5 ? 8 : 4}>`.trim();
  if (!enemy.traits.some(trait => trait.code === 11 && trait.dataId === elementId && trait.value > 1)) {
    enemy.traits.push({ code: 11, dataId: elementId, value: 1.5 });
  }
}
writeJson("Enemies.json", enemies);

const pluginPath = path.join(root, "js", "plugins.js");
const pluginText = fs.readFileSync(pluginPath, "utf8");
const pluginArray = JSON.parse(pluginText.match(/var \$plugins\s*=\s*([\s\S]*);\s*$/)?.[1] || "[]");
if (!pluginArray.some(plugin => plugin.name === "Aurethis_BreakBoost")) {
  pluginArray.push({ name: "Aurethis_BreakBoost", status: true, description: "Sistema de Quebra e Impulso de Crônicas de Aurethis.", parameters: { DefaultShield: "4", BreakDamageRate: "1.5", MaxBoost: "3" } });
  fs.writeFileSync(pluginPath, `// Generated by RPG Maker.\n// Do not edit this file directly.\nvar $plugins =\n${JSON.stringify(pluginArray, null, 2)};\n`, "utf8");
}

console.log(JSON.stringify({ project: root, classes: classSpecs.length, actors: heroes.length, bpSkills: skillRows.length, firstSkillId }));
