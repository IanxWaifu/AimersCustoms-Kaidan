--Scripted by IanxWaifu
--Revelatia - Apolonis
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	s.material_count=2
	s.material={998862}
	s.min_material_count=2
	s.max_material_count=3
	--Two summoning "versions" combined into ONE interactive selection via
	--Fusion.AddProcMultiMixN (see Revelatia - Tempusaltu / c998864 for the full
	--rationale; this card is structurally identical, only its named anchor
	--material's passcode differs). desc (id,4) labels the effect; confirmdesc left
	--nil so the re-select prompt defaults to system 511.
	Fusion.AddProcMultiMixN(c,s.routes,aux.Stringid(id,4))
	--target negate
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(3,id)
	e1:SetTarget(s.negtg)
	e1:SetOperation(s.negop)
	c:RegisterEffect(e1)
	--target negate v2
	local e2=e1:Clone()
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.negcon)
	c:RegisterEffect(e2)
	--Banish cards sent to GY
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e3:SetCode(EFFECT_TO_GRAVE_REDIRECT)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTarget(s.rmtg)
	e3:SetTargetRange(0,LOCATION_ONFIELD)
	e3:SetValue(LOCATION_REMOVED)
	--special summon
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetCountLimit(1,{id,1})
	e4:SetCondition(s.spcon)
	e4:SetTarget(s.sptg)
	e4:SetOperation(s.spop)
	c:RegisterEffect(e4)
end
s.listed_names={id,998862}
s.material_setcode={0x19f}
function s.fil1(c,fc,sub1,sub2)
	return c:IsSummonCode(fc,SUMMON_TYPE_FUSION,fc:GetControler(),998862) or (sub1 and c:CheckFusionSubstitute(fc)) or (sub2 and c:IsHasEffect(511002961))
end
function s.fil2(c,fc,sumtype,sub1,sub2)
	return c:IsType(TYPE_FUSION,fc,sumtype,fc:GetControler()) 
end

--═══════════════════════════════════════════════════════════════════════════════
-- MultiMixN routes (see c998864 for the fully-commented reference). Single-card
-- ROLE predicates: anchor = the "998862 / substitute / additional-material"
-- first slot; body = a 0x19f set-card (two bodies must have DIFFERENT summon-
-- codes); fusion = any TYPE_FUSION monster.
--═══════════════════════════════════════════════════════════════════════════════
function s.role_anchor(rc,fc)
	return rc:IsSummonCode(fc,SUMMON_TYPE_FUSION,fc:GetControler(),998862)
		or rc:CheckFusionSubstitute(fc) or rc:IsHasEffect(511002961)
end
function s.role_body(rc,fc)
	return rc:IsSetCard(0x19f,fc,SUMMON_TYPE_FUSION|MATERIAL_FUSION,fc:GetControler())
end
function s.role_fusion(rc,fc)
	return rc:IsType(TYPE_FUSION,fc,SUMMON_TYPE_FUSION|MATERIAL_FUSION,fc:GetControler())
end

--Route A: exactly 1 anchor + 2 bodies with DIFFERENT summon-codes (3 total).
function s.routeA_valid(sg,e,tp,mg,c)
	if #sg~=3 then return false end
	local fc=e:GetHandler()
	local t={}
	for tc in aux.Next(sg) do t[#t+1]=tc end
	for a=1,3 do
		if s.role_anchor(t[a],fc) then
			local b={}
			for i=1,3 do if i~=a then b[#b+1]=t[i] end end
			if s.role_body(b[1],fc) and s.role_body(b[2],fc)
				and b[1]:GetCode()~=b[2]:GetCode() then
				return true
			end
		end
	end
	return false
end
function s.routeA_ext(sg,e,tp,mg,c)
	if #sg>3 then return false end
	local fc=e:GetHandler()
	local t={}
	for tc in aux.Next(sg) do t[#t+1]=tc end
	local function assign(i,usedanchor,codes)
		if i>#t then return true end
		local rc=t[i]
		if not usedanchor and s.role_anchor(rc,fc) and assign(i+1,true,codes) then return true end
		if s.role_body(rc,fc) and #codes<2 then
			local code=rc:GetCode()
			local dup=false
			for _,k in ipairs(codes) do if k==code then dup=true break end end
			if not dup then
				local nc={}
				for _,k in ipairs(codes) do nc[#nc+1]=k end
				nc[#nc+1]=code
				if assign(i+1,usedanchor,nc) then return true end
			end
		end
		return false
	end
	return assign(1,false,{})
end
function s.routeA_pool(rc,fc)
	return s.role_anchor(rc,fc) or s.role_body(rc,fc)
end

--Route B: exactly 1 anchor + 1 fusion (2 total).
function s.routeB_valid(sg,e,tp,mg,c)
	if #sg~=2 then return false end
	local fc=e:GetHandler()
	local t={}
	for tc in aux.Next(sg) do t[#t+1]=tc end
	return (s.role_anchor(t[1],fc) and s.role_fusion(t[2],fc))
		or (s.role_anchor(t[2],fc) and s.role_fusion(t[1],fc))
end
function s.routeB_ext(sg,e,tp,mg,c)
	if #sg>2 then return false end
	local fc=e:GetHandler()
	local t={}
	for tc in aux.Next(sg) do t[#t+1]=tc end
	local function assign(i,usedanchor,usedfusion)
		if i>#t then return true end
		local rc=t[i]
		if not usedanchor and s.role_anchor(rc,fc) and assign(i+1,true,usedfusion) then return true end
		if not usedfusion and s.role_fusion(rc,fc) and assign(i+1,usedanchor,true) then return true end
		return false
	end
	return assign(1,false,false)
end
function s.routeB_pool(rc,fc)
	return s.role_anchor(rc,fc) or s.role_fusion(rc,fc)
end

s.routes={
	{valid=s.routeA_valid,extendable=s.routeA_ext,poolfilter=s.routeA_pool,minc=3,maxc=3},
	{valid=s.routeB_valid,extendable=s.routeB_ext,poolfilter=s.routeB_pool,minc=2,maxc=2},
}




function s.matfilter(c,fc,sumtype,tp)
	return c:IsType(TYPE_FUSION,fc,sumtype,tp)
end
--The framework (proc_fusion.lua:53) calls a filter FUNCTION as
--  val(c,fc,sumtype,tp,sub,mg,sg,contact)
--NOT (c,fc,sub1,sub2,mg,sg,sumtype). The old signature mislabeled the params
--positionally, so `sumtype` was actually receiving the GROUP sg -- which then got
--passed into IsSummonCode as its Int sumtype param, throwing
--"Parameter 3 should be Int but is Group". Names now match what each position
--actually receives.
function s.ffilter(c,fc,sumtype,tp,sub,mg,sg)
	return c:IsSetCard(0x19f,fc,sumtype,tp) and (not sg or not sg:IsExists(s.fusfilter,1,c,c:GetCode(fc,sumtype,tp),fc,sumtype,tp))
end

function s.fusfilter(c,code,fc,sumtype,tp)
	return c:IsSummonCode(fc,sumtype,tp,code) and not c:IsHasEffect(511002961)
end


--Special Summon Check
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.spcheckfilter,1,nil)
end
function s.spcheckfilter(c)
	return c:IsSetCard(0x19f) and not c:IsType(TYPE_FUSION)
end


--Negate Effect
function s.negfilter(c)
	return c:IsFaceup() and (c:IsType(TYPE_EFFECT) or c:IsType(TYPE_SPELL+TYPE_TRAP)) and not c:IsDisabled()
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_ONFIELD) and chkc:IsControler(1-tp) and s.negfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.negfilter,tp,0,LOCATION_ONFIELD,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	Duel.SelectTarget(tp,s.negfilter,tp,0,LOCATION_ONFIELD,1,1,nil)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and not tc:IsDisabled() then
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		if tc:IsType(TYPE_TRAPMONSTER) then
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e3)
		end
	end
end

function s.rmtg(e,c)
	return Duel.IsPlayerCanRemove(e:GetHandlerPlayer(),c)
end

function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsSummonType(SUMMON_TYPE_FUSION)
end
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x19f) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.spfilter(chkc,e,tp) end
	if chk==0 then return Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	if tc and tc:IsRelateToEffect(e) and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
	Duel.SpecialSummonComplete()
end