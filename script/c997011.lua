--Gryphon Ariyandeus
--Script by Aimer
local s,id=GetID()
Duel.LoadScript('AimersAux.lua')
function s.initial_effect(c)
	c:EnableReviveLimit()
	--Xyz Summon procedure
	Xyz.AddProcedure(c,nil,7,2)
	--Apply the effect of 1 "Gryphon" Spell/Trap, then destroy it
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetHintTiming(TIMING_DAMAGE_STEP,TIMING_STANDBY_PHASE|TIMING_MAIN_END|TIMING_DAMAGE_STEP|TIMINGS_CHECK_MONSTER_E)
	e1:SetCountLimit(1,id)
	e1:SetCost(Cost.DetachFromSelf(1))
	e1:SetTarget(s.aptg)
	e1:SetOperation(s.apop)
	c:RegisterEffect(e1)
	--Special Summon 1 "Gryphon" monster from the Deck
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCondition(function(e,tp,eg) return eg:IsExists(Aimer.GryphonDesFilter,1,nil,tp) end)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
s.listed_series={SET_GRYPHON}
--Returns the activation effect and its event information
function s.geteffect(c,tp)
	if c:IsFacedown() then return c:CheckActivateEffect(false,true,true) end
	--Face-up cards
	local te=c:GetActivateEffect()
	if not te or te:GetCode()~=EVENT_FREE_CHAIN or Duel.IsDamageStep() or not te:CheckCountLimit(tp) then return end
	local con,tg=te:GetCondition(),te:GetTarget()
	local g=Group.CreateGroup()
	if (not con or con(te,tp,g,0,0,nil,0,0)) and (not tg or tg(te,tp,g,0,0,nil,0,0,0)) then return te end
end
function s.apfilter(c,tp)
	return Aimer.IsGryphonST(c) and s.geteffect(c,tp)~=nil
end
function s.aptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		local te=e:GetLabelObject()
		local tg=te and te:GetTarget()
		return tg and tg(e,tp,eg,ep,ev,re,r,rp,0,chkc)
	end
	if chk==0 then return Duel.IsExistingTarget(s.apfilter,tp,LOCATION_STZONE,0,1,nil,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	local tc=Duel.SelectTarget(tp,s.apfilter,tp,LOCATION_STZONE,0,1,1,nil,tp):GetFirst()
	local te,ceg,cep,cev,cre,cr,crp=s.geteffect(tc,tp)
	Duel.ClearTargetCard()
	tc:CreateEffectRelation(e)
	e:SetLabel(0)
	e:SetLabelObject(te)
	local tg=te:GetTarget()
	if tg then tg(e,tp,ceg or eg,cep or ep,cev or ev,cre or re,cr or r,crp or rp,1) end
	Duel.ClearOperationInfo(0)
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,tp,0)
end
function s.apop(e,tp,eg,ep,ev,re,r,rp)
	local te=e:GetLabelObject()
	local tc=te and te:GetHandler()
	if not tc or not tc:IsRelateToEffect(e) then return end
	if tc:IsFacedown() then Duel.ConfirmCards(1-tp,tc) end
	local op=te:GetOperation()
	if op then op(e,tp,eg,ep,ev,re,r,rp) end
	if tc:IsRelateToEffect(e) and tc:IsOnField() then
		Duel.BreakEffect()
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
function s.spfilter(c,e,tp)
	return c:IsSetCard(SET_GRYPHON) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
