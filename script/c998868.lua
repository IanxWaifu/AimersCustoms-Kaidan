--Scripted by IanxWaifu
--Revelatia - Statimento
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	s.material_count=2
	s.material={998866}
	s.min_material_count=2
	s.max_material_count=3
	--Two summoning "versions" combined into ONE interactive selection via
	--Fusion.AddProcMultiMixN (see Revelatia - Tempusaltu / c998864 for the full
	--rationale; this card is structurally identical, only its named anchor
	--material's passcode differs). desc (id,4) labels the effect; confirmdesc left
	--nil so the re-select prompt defaults to system 511.
	Fusion.AddProcMultiMixN(c,s.routes,aux.Stringid(id,4))
	--test
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e1:SetCode(EVENT_BE_MATERIAL)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(s.regcon)
	e1:SetOperation(s.regop)
	c:RegisterEffect(e1)
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e2:SetCode(EVENT_CHAIN_SOLVED)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.descon2)
	e2:SetOperation(s.desop2)
	c:RegisterEffect(e2)
	--Special Summon Material
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,{id,1})
	e3:SetCondition(s.spcon)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EVENT_REMOVE)
	c:RegisterEffect(e4)
	--Set directly
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e5:SetCode(EVENT_BE_MATERIAL)
	e5:SetOperation(s.regop2)
	c:RegisterEffect(e5)
end
s.listed_names={id,998866}
s.material_setcode={0x19f}
function s.fil1(c,fc,sub1,sub2)
	return c:IsSummonCode(fc,SUMMON_TYPE_FUSION,fc:GetControler(),998866) or (sub1 and c:CheckFusionSubstitute(fc)) or (sub2 and c:IsHasEffect(511002961))
end
function s.fil2(c,fc,sumtype,sub1,sub2)
	return c:IsType(TYPE_FUSION,fc,sumtype,fc:GetControler()) 
end

--═══════════════════════════════════════════════════════════════════════════════
-- MultiMixN routes (see c998864 for the fully-commented reference). Single-card
-- ROLE predicates: anchor = the "998866 / substitute / additional-material"
-- first slot; body = a 0x19f set-card (two bodies must have DIFFERENT summon-
-- codes); fusion = any TYPE_FUSION monster.
--═══════════════════════════════════════════════════════════════════════════════
function s.role_anchor(rc,fc)
	return rc:IsSummonCode(fc,SUMMON_TYPE_FUSION,fc:GetControler(),998866)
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


--After Resolve Destroy
--Flag Effect
function s.cfilter(c,tp)
	return c:IsControler(tp) and c:IsSetCard(0x19f) and (c:IsType(TYPE_FUSION) or c:GetPreviousTypeOnField()&TYPE_FUSION==TYPE_FUSION) and c:IsReason(REASON_EFFECT)
end
function s.regcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp) and Duel.GetFlagEffect(tp,id)==0 
end
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	Duel.RegisterFlagEffect(tp,id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
function s.descon2(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFlagEffect(tp,id+1)>0 then return end
	return Duel.GetFlagEffect(tp,id)>0 
end
function s.desfilter(c,e)
	return c:IsDestructable(e)
end
function s.desop2(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetMatchingGroup(s.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil,e)
	if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then
		Duel.RegisterFlagEffect(tp,id+1,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
		Duel.BreakEffect()
		Duel.Hint(HINT_CARD,0,id)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local dg=g:Select(tp,1,1,nil)
		Duel.HintSelection(dg)
		Duel.Destroy(dg,REASON_EFFECT)
	end
end

--Special Summon Material
function s.spfilter(c,e,tp)
	return c:IsControler(tp) and c:IsSetCard(0x19f) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and (c:IsLocation(LOCATION_GRAVE) or (c:IsFaceup() and c:IsLocation(LOCATION_REMOVED)))
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	return eg:IsExists(s.spfilter,1,nil,e,tp) 
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local g=eg:Filter(s.spfilter,nil,e,tp)
	local tc=nil
	if #g>1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		tc=g:Select(tp,1,1,nil)
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		tc=g:Select(tp,1,1,nil):GetFirst()
	end
	if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)~=0 then 
		local c=e:GetHandler()
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
	end
	Duel.SpecialSummonComplete()
end


--Set to field
function s.regop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:GetPreviousLocation()~=c:GetLocation() and c:IsReason(REASON_MATERIAL) then
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,2))
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetRange(c:GetLocation())
		e1:SetCountLimit(1,{id,2})
		e1:SetTarget(s.settg)
		e1:SetOperation(s.setop)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end

function s.setfilter(c)
	return c:IsSetCard(0x19f) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSSetable()
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SSet(tp,g:GetFirst())
	end
end