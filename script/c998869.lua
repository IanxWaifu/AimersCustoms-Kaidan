--Scripted by IanxWaifu
--Revelatia - Archanitio
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	s.material_count=2
	s.material={998863}
	s.min_material_count=2
	s.max_material_count=3
	--Two summoning "versions" combined into ONE interactive selection via
	--Fusion.AddProcMultiMixN (see Revelatia - Tempusaltu / c998864 for the full
	--rationale; this card is structurally identical, only its named anchor
	--material's passcode differs). desc (id,4) labels the effect; confirmdesc left
	--nil so the re-select prompt defaults to system 511.
	Fusion.AddProcMultiMixN(c,s.routes,aux.Stringid(id,4))
	--Banish 1 from GY and 1 of your opponent's cards
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.rmcon)
	e1:SetTarget(s.rmtg)
	e1:SetOperation(s.rmop)
	c:RegisterEffect(e1)
	--Banish top Card
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,{id,1})
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
	--Add from GY
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_REMOVE)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,{id,2})
	e3:SetCondition(s.thcon)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
end
s.listed_names={id,998863}
s.material_setcode={0x19f}
function s.fil1(c,fc,sub1,sub2)
	return c:IsSummonCode(fc,SUMMON_TYPE_FUSION,fc:GetControler(),998863) or (sub1 and c:CheckFusionSubstitute(fc)) or (sub2 and c:IsHasEffect(511002961))
end
function s.fil2(c,fc,sumtype,sub1,sub2)
	return c:IsType(TYPE_FUSION,fc,sumtype,fc:GetControler()) 
end

--═══════════════════════════════════════════════════════════════════════════════
-- MultiMixN routes (see c998864 for the fully-commented reference). Single-card
-- ROLE predicates: anchor = the "998863 / substitute / additional-material"
-- first slot; body = a 0x19f set-card (two bodies must have DIFFERENT summon-
-- codes); fusion = any TYPE_FUSION monster.
--═══════════════════════════════════════════════════════════════════════════════
function s.role_anchor(rc,fc)
	return rc:IsSummonCode(fc,SUMMON_TYPE_FUSION,fc:GetControler(),998863)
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

--Banish field and GY
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,LOCATION_GRAVE,0,1,nil)
		and Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g1=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,LOCATION_GRAVE,0,1,1,nil)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g2=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,1,nil)
	g1:Merge(g2)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g1,2,0,0)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local tg=g:Filter(Card.IsRelateToEffect,nil,e)
	if #tg>0 then
		Duel.Remove(tg,POS_FACEUP,REASON_EFFECT)
	end
end

--Banish top Deck
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=1 end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,0,tp,1)
end
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetDecktopGroup(tp,1)
	local tc=g:GetFirst()
	local g2=Duel.GetMatchingGroup(aux.FaceupFilter(Card.IsSetCard,0x19f),tp,LOCATION_MZONE,0,nil)
	if Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)==1 and g2 then
	local tc2=g2:GetFirst()
	for tc2 in aux.Next(g2) do
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(500)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc2:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UPDATE_DEFENSE)
		tc2:RegisterEffect(e2)
		local e3=Effect.CreateEffect(e:GetHandler())
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
		e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e3:SetCountLimit(1)
		e3:SetValue(s.valcon)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc2:RegisterEffect(e3)
		end
	end
end
function s.valcon(e,re,r,rp)
	return (r&REASON_BATTLE+REASON_EFFECT)~=0
end

--Add from GY
function s.egfilter(c,e,tp)
	return c:IsControler(tp) and c:IsSetCard(0x19f) and c:IsFaceup()
end
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.egfilter,1,nil,e,tp) 
end
function s.thfilter(c)
	return c:IsSetCard(0x19f) and c:IsAbleToHand() and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
function s.actfilter(c,tp)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsSetCard(0x19f) and c:GetActivateEffect():IsActivatable(tp,true,true) 
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	if g and Duel.SendtoHand(g,nil,REASON_EFFECT)~=0 and Duel.IsExistingMatchingCard(s.actfilter,tp,LOCATION_HAND,0,1,nil,tp) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
		local sg=Duel.SelectMatchingCard(tp,s.actfilter,tp,LOCATION_HAND,0,1,1,nil,tp)
		local tc=sg:GetFirst()
		local te=tc:GetActivateEffect()
		if not te then return end
		e:GetHandler():RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,0)
		local pre={Duel.GetPlayerEffect(tp,EFFECT_CANNOT_ACTIVATE)}
		if pre[1] then
			for i,eff in ipairs(pre) do
				local prev=eff:GetValue()
				if type(prev)~='function' or prev(eff,te,tp) then return end
			end
		end
		if tc then
		Duel.HintSelection(sg)
		te:UseCountLimit(tp,1)
			local tpe=tc:GetType()
			local tg=te:GetTarget()
			local co=te:GetCost()
			local op=te:GetOperation()
			e:SetCategory(te:GetCategory())
			e:SetProperty(te:GetProperty())
			Duel.ClearTargetCard()
			local loc=LOCATION_SZONE
			if (tpe&TYPE_FIELD)~=0 then
				loc=LOCATION_FZONE
				local fc=Duel.GetFieldCard(1-tp,LOCATION_SZONE,5)
				if Duel.IsDuelType(DUEL_1_FIELD) then
					if fc then Duel.Destroy(fc,REASON_RULE) end
					fc=Duel.GetFieldCard(tp,LOCATION_SZONE,5)
					if fc and Duel.Destroy(fc,REASON_RULE)==0 then Duel.SendtoGrave(tc,REASON_RULE) end
				else
					fc=Duel.GetFieldCard(tp,LOCATION_SZONE,5)
					if fc and Duel.SendtoGrave(fc,REASON_RULE)==0 then Duel.SendtoGrave(tc,REASON_RULE) end
				end
			end
				Duel.MoveToField(tc,tp,tp,loc,POS_FACEUP,true)
			if (tpe&TYPE_FIELD)==TYPE_FIELD then
				Duel.MoveSequence(tc,5)
			end
			Duel.Hint(HINT_CARD,0,tc:GetCode())
			tc:CreateEffectRelation(te)
			if (tpe&TYPE_EQUIP+TYPE_CONTINUOUS+TYPE_FIELD)==0 then
				tc:CancelToGrave(false)
			end
			if te:GetCode()==EVENT_CHAINING then
				local chain=Duel.GetCurrentChain()-1
				local te2=Duel.GetChainInfo(chain,CHAININFO_TRIGGERING_EFFECT)
				local tc=te2:GetHandler()
				local g=Group.FromCards(tc)
				local p=tc:GetControler()
				if co then co(te,tp,g,p,chain,te2,REASON_EFFECT,p,1) end
				if tg then tg(te,tp,g,p,chain,te2,REASON_EFFECT,p,1) end
			elseif te:GetCode()==EVENT_FREE_CHAIN then
				if co then co(te,tp,eg,ep,ev,re,r,rp,1) end
				if tg then tg(te,tp,eg,ep,ev,re,r,rp,1) end
			else
				local res,teg,tep,tev,tre,tr,trp=Duel.CheckEvent(te:GetCode(),true)
				if co then co(te,tp,teg,tep,tev,tre,tr,trp,1) end
				if tg then tg(te,tp,teg,tep,tev,tre,tr,trp,1) end
			end
			Duel.BreakEffect()
			local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
			if g then
				local etc=g:GetFirst()
				while etc do
					etc:CreateEffectRelation(te)
					etc=g:GetNext()
				end
			end
			tc:SetStatus(STATUS_ACTIVATED,true)
			if not tc:IsDisabled() then
				if te:GetCode()==EVENT_CHAINING then
					local chain=Duel.GetCurrentChain()-1
					local te2=Duel.GetChainInfo(chain,CHAININFO_TRIGGERING_EFFECT)
					local tc=te2:GetHandler()
					local g=Group.FromCards(tc)
					local p=tc:GetControler()
					if op then op(te,tp,g,p,chain,te2,REASON_EFFECT,p) end
				elseif te:GetCode()==EVENT_FREE_CHAIN then
					if op then op(te,tp,eg,ep,ev,re,r,rp) end
				else
					local res,teg,tep,tev,tre,tr,trp=Duel.CheckEvent(te:GetCode(),true)
					if op then op(te,tp,teg,tep,tev,tre,tr,trp) end
				end
			else
				--insert negated animation here
			end
			Duel.RaiseEvent(Group.CreateGroup(tc),EVENT_CHAIN_SOLVED,te,0,tp,tp,Duel.GetCurrentChain())
			if g and tc:IsType(TYPE_EQUIP) and not tc:GetEquipTarget() then
				Duel.Equip(tp,tc,g:GetFirst())
			end
			tc:ReleaseEffectRelation(te)
			if etc then
				etc=g:GetFirst()
				while etc do
					etc:ReleaseEffectRelation(te)
					etc=g:GetNext()
				end
			end
		end
	end
end
