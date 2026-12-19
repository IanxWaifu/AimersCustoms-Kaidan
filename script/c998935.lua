--Scripted by Aimer
--Iron Saga - Andrometeor, Full Ordinal Link
local s,id=GetID()
function s.initial_effect(c)
	--xyz summon
	c:EnableReviveLimit()
	--Special Summon Proc -- QPROC, fires the instant the 4th Ordinal completes
	--the set (EVENT_CUSTOM+id, raised by s.checkop below), not a standing quick
	--effect the player can hold and activate whenever all 4 happen to be true.
	local e0=Effect.CreateEffect(c)
	e0:SetDescription(aux.Stringid(id,0))
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_CANNOT_NEGATE+EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e0:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_QPROC)
	e0:SetCode(EVENT_CUSTOM+id)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetHintTiming(0,TIMING_END_PHASE)
	e0:SetCountLimit(1,id)
	e0:SetTarget(s.xyztgEP)
	e0:SetCondition(s.xyzconEP)
	e0:SetOperation(s.xyzopEP)
	e0:SetValue(SUMMON_TYPE_XYZ)
	c:RegisterEffect(e0)
	--Unaffected
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(s.imcon)
	e1:SetValue(s.efilter)
	c:RegisterEffect(e1)
	--remove material
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.matcon)
	e2:SetOperation(s.matop)
	c:RegisterEffect(e2,false,REGISTER_FLAG_DETACH_XMAT)
	--To Extra
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(s.tdcon)
	e3:SetOperation(s.tdop)
	c:RegisterEffect(e3)
	--Banish
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,3))
	e4:SetCategory(CATEGORY_REMOVE)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e4:SetCountLimit(1,{id,1})
	e4:SetTarget(s.rmtg)
	e4:SetOperation(s.rmop)
	c:RegisterEffect(e4)
	--Remove Attacking
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,0))
	e5:SetCategory(CATEGORY_REMOVE)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e5:SetCode(EVENT_BATTLE_START)
	e5:SetTarget(s.rmtg2)
	e5:SetOperation(s.rmop2)
	c:RegisterEffect(e5)
	--Search
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(id,1))
	e6:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e6:SetType(EFFECT_TYPE_IGNITION)
	e6:SetCountLimit(1,{id,2})
	e6:SetRange(LOCATION_MZONE)
	e6:SetCost(s.thcost)
	e6:SetTarget(s.thtg)
	e6:SetOperation(s.thop)
	c:RegisterEffect(e6,false,REGISTER_FLAG_DETACH_XMAT)
	aux.GlobalCheck(s,function()
		local ge1=Effect.CreateEffect(c)
		ge1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_TO_HAND)
		ge1:SetOperation(s.checkop)
		Duel.RegisterEffect(ge1,0)
	end)
end

s.listed_series={0x12EC}
s.listed_names={id}

--Ordinal set tracking. ONE shared bitmask flag (Duel.MarkSetFlag, utility.lua)
--instead of 4 separate hardcoded flag-effect IDs -- and, unlike the old version
--(which just set flags for a later quick effect to poll), fires
--EVENT_CUSTOM+id the INSTANT the 4th (final) bit completes the set.
--EVENT_CUSTOM+id is this card's OWN unique event, scoped by its own passcode --
--no coordination needed with any other card's custom event.
--Duel.RaiseEvent immediately opens a QPROC window for whatever it just raised
--(operations.cpp, verified directly) -- that IS the mechanism that turns "the
--set completed" into "the Xyz Summon window opens right now".
local KAIDAN_ORDINAL_SET_CODE=998970
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	local newmask=nil
	for tc in aux.Next(eg) do
		if tc:IsPreviousLocation(LOCATION_MZONE) then
			local bit=nil
			if tc:IsCode(998920) then bit=0x1
			elseif tc:IsCode(998921) then bit=0x2
			elseif tc:IsCode(998922) then bit=0x4
			elseif tc:IsCode(998923) then bit=0x8 end
			if bit then
				newmask=Duel.MarkSetFlag(tp,KAIDAN_ORDINAL_SET_CODE,bit,RESET_PHASE+PHASE_END)
			end
		end
	end
	if newmask==0xF then
		Duel.RaiseEvent(e:GetHandler(),EVENT_CUSTOM+id,e,0,tp,tp,0)
	end
end
--Property Checks
function s.xyzfilter(c,e,tp,xyz)
    --xyz = the Xyz monster (Andrometeor). IsCanBeXyzMaterial's FIRST arg must be
    --the Xyz monster being summoned, NOT the candidate itself -- passing the
    --candidate (c:IsCanBeXyzMaterial(c,tp)) asked "can this Ordinal be a material
    --for ITSELF", which the core evaluated as false for the returned-to-hand
    --Ordinals, so the material group came back EMPTY and the summon fizzled with
    --nothing to select. When xyz is nil (the chk==0 existence pre-check, before a
    --specific monster is in play) fall back to a plain nil scard, which only
    --relaxes the per-monster material check for the existence test.
    return (c:IsCode(998920) or c:IsCode(998921) or c:IsCode(998922) or c:IsCode(998923)) and c:IsMonster() and c:IsCanBeXyzMaterial(xyz,tp) and ((c:IsFaceup() and c:IsLocation(LOCATION_REMOVED+LOCATION_MZONE)) or c:IsLocation(LOCATION_HAND+LOCATION_GRAVE))
end
function s.rescon(checkfunc)
    return function(sg,e,tp,mg)
        return sg:CheckDifferentProperty(checkfunc)
    end
end


function s.xyztgEP(e,tp,eg,ep,ev,re,r,rp,chk,c,must,g,min,max)
	if chk==0 then return Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_REMOVED+LOCATION_GRAVE,0,1,nil,e,tp,nil) end
	--Interactive material selection. c is the Xyz monster (Andrometeor); it is
	--threaded into s.xyzfilter as the `xyz` arg so IsCanBeXyzMaterial evaluates the
	--candidate against the ACTUAL monster being summoned (see s.xyzfilter). Passing
	--the candidate as its own scard made the group empty and the summon fizzle.
	local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.xyzfilter),tp,LOCATION_HAND+LOCATION_REMOVED+LOCATION_GRAVE+LOCATION_MZONE,0,nil,e,tp,c)
	local checkfunc=aux.PropertyTableFilter(Card.GetCode,998920,998921,998922,998923)
	local og=aux.SelectUnselectGroup(sg,e,tp,1,4,s.rescon(checkfunc),1,tp,HINTMSG_CONFIRM,s.rescon(checkfunc))
	if #og==0 then return false end
	og:KeepAlive()
	e:SetLabelObject(og)
	return true
end

--Xyz Conditions
--Defensive re-check, not the primary gate: the QPROC only ever runs because
--EVENT_CUSTOM+id was raised, which s.checkop only does the instant the set is
--already complete -- but re-verifying costs nothing and guards against this
--same event code ever being raised from somewhere else in the future.
function s.xyzconEP(e,tp,eg,ep,ev,re,r,rp)
    return Duel.IsSetFlagComplete(tp,KAIDAN_ORDINAL_SET_CODE,0xF)
end


--Xyz Summon EP
--Retrieves the materials s.xyztgEP already selected and stores SetMaterial +
--Overlay -- does NOT call Duel.SpecialSummon or c:CompleteProcedure() itself.
--Both are handled by the core's OWN SpSummonRule pipeline once this Operation
--returns (verified directly: case 15 sets STATUS_PROC_COMPLETE and case 4+
--calls move_to_field automatically for every rule-based summon, singular or
--group), matching every other rule-summon proc in this codebase (Fusion/
--Synchro/Xyz/Link/Pendulum never call Duel.SpecialSummon from their own
--Operation either) -- the OLD quick-effect version needed the manual calls
--only because it bypassed this pipeline entirely.
function s.xyzopEP(e,tp,eg,ep,ev,re,r,rp,c,must,g,min,max)
    local og=e:GetLabelObject()
    if not og then return end
    c:SetMaterial(og)
    Duel.RegisterFlagEffect(0,id+1,RESET_CHAIN,0,1)
    Duel.Overlay(c,og)
    Duel.ShuffleHand(tp)
end

--Immune Eff
function s.imcon(e)
	return e:GetHandler():GetOverlayCount()>0
end
function s.efilter(e,re,rp)
	if not re:IsActiveType(TYPE_SPELL+TYPE_TRAP+TYPE_MONSTER) then return false end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return true end
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	return (not g:IsContains(e:GetHandler()))
end

--Remove Mat
function s.matcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.GetTurnPlayer()~=tp
end
function s.matop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:GetOverlayCount()>0 then
		c:RemoveOverlayCard(tp,1,1,REASON_EFFECT)
	end
end

--To Extra
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetOverlayCount()==0
end
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetHandler():GetOverlayCount()==0 then return end 
	Duel.SendtoDeck(e:GetHandler(),nil,2,REASON_EFFECT)
end

--Banish
function s.rmfilter(c)
	return c:IsAbleToRemove()
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,LOCATION_MZONE+LOCATION_GRAVE,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_MZONE+LOCATION_GRAVE)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.rmfilter),tp,LOCATION_MZONE+LOCATION_GRAVE,LOCATION_MZONE+LOCATION_GRAVE,1,2,nil)
	if #g>0 then
		Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	end
end

--Opponents Battling Monster
function s.rmtg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=e:GetHandler():GetBattleTarget()
	if chk==0 then return tc and tc:IsControler(1-tp) and tc:IsAbleToRemove(tp) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,tc,1,0,0)
end
function s.rmop2(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetBattleTarget()
	if tc and tc:IsRelateToBattle() then
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end

--Search
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
function s.thfilter(c)
	return c:IsSetCard(0x12EC) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end
