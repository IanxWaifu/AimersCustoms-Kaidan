--Gryphon's Assault
--Script by Aimer
local s,id=GetID()
Duel.LoadScript('AimersAux.lua')
function s.initial_effect(c)
	--Banish the opponent's battling monster
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_BATTLE_START)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.rmcon)
	e1:SetTarget(s.rmtg)
	e1:SetOperation(s.rmop)
	c:RegisterEffect(e1)
	--Protect the first "Gryphon" card(s) targeted this turn
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetCountLimit(1,{id,1})
	e2:SetCondition(Aimer.GryphonDesCon)
	e2:SetOperation(s.immop)
	c:RegisterEffect(e2)
end
s.listed_series={SET_GRYPHON}
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	local bc,oc=Duel.GetBattleMonster(tp)
	return bc and oc and bc:IsFaceup() and bc:IsSetCard(SET_GRYPHON)
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local bc,oc=Duel.GetBattleMonster(tp)
	if chk==0 then return oc and oc:IsAbleToRemove() end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,oc,1,tp,0)
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		Duel.SetChainLimit(function(re,rp,tp) return rp==tp or not re:IsMonsterEffect() end)
	end
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local bc,oc=Duel.GetBattleMonster(tp)
	if not oc or not oc:IsRelateToBattle() then return end
	aux.RemoveUntil(oc,nil,REASON_EFFECT,PHASE_END,id,e,tp,aux.DefaultFieldReturnOp)
	if not oc:IsLocation(LOCATION_REMOVED) then return end
	if bc and bc:IsRelateToBattle() and bc:IsFaceup() and Aimer.GryphonPairCheck(tp) then
		Duel.BreakEffect()
		--Can make a second attack
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(id,2))
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CLIENT_HINT)
		e1:SetCode(EFFECT_EXTRA_ATTACK)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_BATTLE)
		bc:RegisterEffect(e1)
	end
end
function s.immop(e,tp,eg,ep,ev,re,r,rp)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1)
	e1:SetCondition(s.tgcon)
	e1:SetOperation(s.tgop)
	e1:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(e1,tp)
	aux.RegisterClientHint(e:GetHandler(),0,tp,1,0,aux.Stringid(id,3))
end
function s.tgfilter(c,tp)
	return c:IsOnField() and c:IsControler(tp) and Aimer.IsGryphon(c)
end
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	if rp==tp or not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return g and g:IsExists(s.tgfilter,1,nil,tp)
end
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_CARD,0,id)
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS):Filter(s.tgfilter,nil,tp)
	for tc in g:Iter() do
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_SET_AVAILABLE)
		e1:SetCode(EFFECT_IMMUNE_EFFECT)
		e1:SetLabelObject(re)
		e1:SetValue(function(e,te) return te==e:GetLabelObject() end)
		e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_CHAIN)
		tc:RegisterEffect(e1,true)
	end
	e:Reset()
end
