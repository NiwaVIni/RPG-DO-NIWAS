/*:
 * @target MZ
 * @plugindesc Sistema Aurethis de Quebra e Impulso para batalhas por turno.
 * @author Codex
 *
 * @param DefaultShield
 * @text Escudo padrão
 * @type number
 * @min 1
 * @default 4
 *
 * @param BreakDamageRate
 * @text Multiplicador de dano na Quebra
 * @type number
 * @decimals 2
 * @default 1.5
 *
 * @param MaxBoost
 * @text Máximo de Impulso
 * @type number
 * @min 1
 * @default 3
 *
 * @help
 * Coloque <AurethisShield: X> nas notas de um inimigo para definir o Escudo.
 * Acertar uma fraqueza elemental remove 1 ponto de Escudo por acerto.
 * Com Escudo 0 o inimigo perde o próximo turno e recebe dano ampliado.
 * No comando de batalha dos heróis, selecione Impulso para escolher de 0 a 3
 * pontos. Cada ponto acrescenta 25% de dano; no ataque normal, também dá
 * um acerto adicional.
 */

(() => {
  "use strict";
  const params = PluginManager.parameters("Aurethis_BreakBoost");
  const defaultShield = Number(params.DefaultShield || 4);
  const breakDamageRate = Number(params.BreakDamageRate || 1.5);
  const maxBoost = Number(params.MaxBoost || 3);

  const enemyShieldMax = enemy => {
    const match = enemy.enemy().note.match(/<AurethisShield:\s*(\d+)>/i);
    return Math.max(1, Number(match?.[1] || defaultShield));
  };

  const enemyInitMembers = Game_Enemy.prototype.initMembers;
  Game_Enemy.prototype.initMembers = function() {
    enemyInitMembers.call(this);
    this._aurethisShield = 0;
    this._aurethisShieldMax = 0;
    this._aurethisBrokenTurns = 0;
  };

  const enemySetup = Game_Enemy.prototype.setup;
  Game_Enemy.prototype.setup = function(enemyId, x, y) {
    enemySetup.call(this, enemyId, x, y);
    this._aurethisShieldMax = enemyShieldMax(this);
    this._aurethisShield = this._aurethisShieldMax;
  };

  Game_Enemy.prototype.aurethisIsBroken = function() {
    return this._aurethisBrokenTurns > 0;
  };

  Game_Enemy.prototype.aurethisBreak = function() {
    if (this.aurethisIsBroken()) return;
    this._aurethisShield = 0;
    this._aurethisBrokenTurns = 1;
    this.clearActions();
    BattleManager._logWindow?.push("addText", `${this.name()} sofreu QUEBRA!`);
  };

  Game_Enemy.prototype.aurethisHitWeakness = function() {
    if (this.aurethisIsBroken()) return;
    this._aurethisShield = Math.max(0, this._aurethisShield - 1);
    BattleManager._logWindow?.push("addText", `Fraqueza atingida! Escudo de ${this.name()}: ${this._aurethisShield}/${this._aurethisShieldMax}`);
    if (this._aurethisShield === 0) this.aurethisBreak();
  };

  const enemyMakeActions = Game_Enemy.prototype.makeActions;
  Game_Enemy.prototype.makeActions = function() {
    if (this.aurethisIsBroken()) {
      this.clearActions();
      return;
    }
    enemyMakeActions.call(this);
  };

  const enemyOnTurnEnd = Game_Enemy.prototype.onTurnEnd;
  Game_Enemy.prototype.onTurnEnd = function() {
    enemyOnTurnEnd.call(this);
    if (this._aurethisBrokenTurns > 0) {
      this._aurethisBrokenTurns--;
      if (this._aurethisBrokenTurns === 0) {
        this._aurethisShield = this._aurethisShieldMax;
        BattleManager._logWindow?.push("addText", `${this.name()} recuperou o Escudo.`);
      }
    }
  };

  const actorOnBattleStart = Game_Actor.prototype.onBattleStart;
  Game_Actor.prototype.onBattleStart = function(advantageous) {
    actorOnBattleStart.call(this, advantageous);
    this._aurethisBoost = 1;
    this._aurethisBoostUse = 0;
  };

  const actorOnTurnEnd = Game_Actor.prototype.onTurnEnd;
  Game_Actor.prototype.onTurnEnd = function() {
    actorOnTurnEnd.call(this);
    this._aurethisBoost = Math.min(maxBoost, (this._aurethisBoost || 0) + 1);
  };

  const actorCommandList = Window_ActorCommand.prototype.makeCommandList;
  Window_ActorCommand.prototype.makeCommandList = function() {
    actorCommandList.call(this);
    if (this._actor) {
      const selected = this._actor._aurethisBoostUse || 0;
      const stored = this._actor._aurethisBoost || 0;
      this.addCommand(`Impulso ${selected}/${stored}`, "aurethisBoost", stored > 0);
    }
  };

  const sceneCreateActorCommandWindow = Scene_Battle.prototype.createActorCommandWindow;
  Scene_Battle.prototype.createActorCommandWindow = function() {
    sceneCreateActorCommandWindow.call(this);
    this._actorCommandWindow.setHandler("aurethisBoost", this.commandAurethisBoost.bind(this));
  };

  Scene_Battle.prototype.commandAurethisBoost = function() {
    const actor = BattleManager.actor();
    actor._aurethisBoostUse = ((actor._aurethisBoostUse || 0) + 1) % ((actor._aurethisBoost || 0) + 1);
    this._actorCommandWindow.refresh();
    this._actorCommandWindow.activate();
  };

  Game_Action.prototype.aurethisBoostLevel = function() {
    const subject = this.subject();
    return subject?.isActor() ? Number(subject._aurethisBoostUse || 0) : 0;
  };

  const actionRepeats = Game_Action.prototype.numRepeats;
  Game_Action.prototype.numRepeats = function() {
    const repeats = actionRepeats.call(this);
    return this.isAttack() ? repeats + this.aurethisBoostLevel() : repeats;
  };

  const actionDamageValue = Game_Action.prototype.makeDamageValue;
  Game_Action.prototype.makeDamageValue = function(target, critical) {
    let value = actionDamageValue.call(this, target, critical);
    if (value > 0 && target instanceof Game_Enemy && target.aurethisIsBroken()) value = Math.round(value * breakDamageRate);
    const boost = this.aurethisBoostLevel();
    if (value > 0 && boost > 0) value = Math.round(value * (1 + boost * 0.25));
    return value;
  };

  const actionApply = Game_Action.prototype.apply;
  Game_Action.prototype.apply = function(target) {
    const boost = this.aurethisBoostLevel();
    const useBoost = !this._aurethisBoostSpent && boost > 0;
    if (useBoost) {
      this.subject()._aurethisBoost -= boost;
      this.subject()._aurethisBoostUse = 0;
      this._aurethisBoostSpent = true;
    }
    actionApply.call(this, target);
    if (target instanceof Game_Enemy && target.result().isHit() && this.calcElementRate(target) > 1) target.aurethisHitWeakness();
  };

  const spriteEnemyInitMembers = Sprite_Enemy.prototype.initMembers;
  Sprite_Enemy.prototype.initMembers = function() {
    spriteEnemyInitMembers.call(this);
    this._aurethisShieldSprite = new Sprite(new Bitmap(180, 42));
    this._aurethisShieldSprite.anchor.x = 0.5;
    this.addChild(this._aurethisShieldSprite);
  };

  const spriteEnemyUpdate = Sprite_Enemy.prototype.update;
  Sprite_Enemy.prototype.update = function() {
    spriteEnemyUpdate.call(this);
    const enemy = this._enemy;
    const sprite = this._aurethisShieldSprite;
    if (!enemy || !sprite) return;
    const bitmap = sprite.bitmap;
    bitmap.clear();
    sprite.y = -Math.max(50, this.height / 2 + 42);
    bitmap.fontSize = 18;
    if (enemy.aurethisIsBroken()) {
      bitmap.textColor = "#ffd54a";
      bitmap.drawText("QUEBRA!", 0, 0, 180, 26, "center");
    } else {
      bitmap.textColor = "#ffffff";
      bitmap.drawText(`ESCUDO  ${enemy._aurethisShield}/${enemy._aurethisShieldMax}`, 0, 0, 180, 22, "center");
      const width = 140;
      bitmap.fillRect(20, 27, width, 8, "#24263d");
      bitmap.fillRect(20, 27, width * enemy._aurethisShield / enemy._aurethisShieldMax, 8, "#58bce8");
    }
  };
})();
