--Scripted by IanxWaifu
--Voltaic Artifact- Molgrav
local s,id=GetID()
Duel.LoadScript('AimersAux.lua')
function s.initial_effect(c)
	aux.AddEquipProcedure(c,nil,aux.FilterBoolFunction(Card.IsSetCard,SET_VOLTAIC))
	Aimer.AddVoltaicEquipEffect(c,id,s)
	-- Negate Effects of Equipped Monster
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,3))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCountLimit(1,{id,1})
	e1:SetCost(s.setcost1)
	e1:SetTarget(s.settg)
	e1:SetOperation(s.setop)
	c:RegisterEffect(e1)
end
s.listed_names = {id}
s.listed_series = {SET_VOLTAIC_ARTIFACT}


function s.setcost1(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local tc=c:GetEquipTarget()
	if tc==nil then return false end
	if not tc:IsFaceup() or tc:IsDisabled() then return false end
	if chk==0 then return tc:IsFaceup() and not tc:IsDisabled() end
	Duel.NegateRelatedChain(tc,RESET_TURN_SET)
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e1)
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_DISABLE_EFFECT)
	e2:SetValue(RESET_TURN_SET)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e2)
end


function s.tgfilter1(c,e,tp)
	return not c:IsDisabled() --[[c:GetColumnGroup():IsExists(s.columnfilter1,1,nil,e,tp) and --]]
end

function s.tgfilter2(c,e,tp)
	return c:GetColumnGroup():IsExists(s.columnfilter2,1,nil,e,tp) and c:IsDestructable(e)
end

--[[function s.columnfilter1(c,e,tp)
	return c:IsControler(tp) and c==e:GetHandler():GetEquipTarget()
end--]]

function s.columnfilter2(c,e,tp)
	return c:IsControler(tp) and c==e:GetHandler()
end

function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=true
	local b2=Duel.GetMatchingGroup(s.tgfilter2,tp,0,LOCATION_ONFIELD,nil,e,tp)
	if chk==0 then return b1 or #b2>0 end
	local op=0
	if b1 and #b2>0 then
		op=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))
	elseif b1 then
		op=Duel.SelectOption(tp,aux.Stringid(id,1))
	else
		op=Duel.SelectOption(tp,aux.Stringid(id,2))+1
	end
	e:SetLabel(op)
	if op==0 then
		e:SetCategory(CATEGORY_DISABLE)
		Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,1-tp,LOCATION_ONFIELD)
	else
		e:SetCategory(CATEGORY_DESTROY)
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,1-tp,LOCATION_ONFIELD)
	end
end

function s.desfilter(c,tp)
    return c:IsControler(1-tp)
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local op=e:GetLabel()
	local eq=c:GetEquipTarget()
	if not c:IsRelateToEffect(e) then return end
	if op==0 then
		-- Disable Effects
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_FIELD)
		e3:SetCode(EFFECT_DISABLE)
		e3:SetTargetRange(0,LOCATION_ONFIELD)
		e3:SetLabelObject(eq)
		e3:SetCondition(s.discon)
		e3:SetTarget(s.distg)
		e3:SetReset(RESET_PHASE|PHASE_END,2)
		Duel.RegisterEffect(e3,tp)
		local e4=e3:Clone()
		e4:SetCode(EFFECT_DISABLE_EFFECT)
		Duel.RegisterEffect(e4,tp)
		local zmask=s.ColumnFXMask(eq,1-tp)
		if zmask~=0 then
			Duel.Hint(HINT_ZONE,1-tp,ZoneFX(ZONEFX_COLUMN_ZAP,zmask))  -- one-shot
			Duel.Hint(HINT_ZONE,1-tp,ZoneFX(ZONEFX_NEGATED,zmask))  -- lingers
			--The grey wash has to end WHEN THE DISABLE ENDS, and it used to end a
			--turn early. e3/e4 are RESET_PHASE|PHASE_END with a count of 2: they
			--live through THIS turn's End Phase and reset at the next one. e5 was
			--EVENT_PHASE+PHASE_END with SetCountLimit(1), so it fired at the first
			--End Phase it saw -- this turn's -- and wiped the wash while the cards
			--underneath it were still negated.
			--
			--The turn it was registered on now rides in the label above the mask
			--(the mask is 13 bits, 0-12), and the condition refuses to fire while
			--the turn count is unchanged. The reset goes to 3 so e5 is certain to
			--still be alive at that second End Phase rather than racing e3/e4's own
			--reset -- which costs nothing, because firing once retires it anyway.
			--
			--The equip target rides in the LabelObject too, so the wash also lifts
			--at the End Phase after that monster leaves the field: s.discon has
			--already stopped the disable by then, and a wash with nothing behind it
			--is worse than one that ends early.
			local e5=Effect.CreateEffect(c)
			e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e5:SetCode(EVENT_PHASE+PHASE_END)
			e5:SetRange(LOCATION_ONFIELD)
			e5:SetCountLimit(1)
			e5:SetLabel(zmask|(Duel.GetTurnCount()<<16))
			e5:SetLabelObject(eq)
			e5:SetCondition(s.fxclearcon)
			e5:SetReset(RESET_PHASE|PHASE_END,2)
			e5:SetOperation(s.fxclear)
			Duel.RegisterEffect(e5,tp)
		end
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
		local sg=c:GetColumnGroup():Filter(s.desfilter,nil,tp)
		Duel.Destroy(sg,REASON_EFFECT)
	end
end

function s.discon(e)
    local eq = e:GetLabelObject()
    return eq and eq:IsOnField()
end


function s.distg(e,c)
    local eq=e:GetLabelObject()
    if not eq or not eq:IsOnField() then return false end
    local cgz=0
    for tc in aux.Next(eq:GetColumnGroup()) do
        cgz=cgz|(1<<tc:GetSequence())
    end
    return c:IsFaceup() and (c:IsType(TYPE_EFFECT) or c:IsSpellTrap()) and (1<<c:GetSequence())&cgz~=0
end

function s.ColumnFXMask(anchor,pl)
	if not anchor or not anchor:IsOnField() then return 0 end
	local mz=Duel.GetColumnMZone(anchor,0,0,pl, true)
	local sz=Duel.GetColumnSZone(anchor,0,0,pl)
	if anchor:IsControler(pl) then
		local seq=anchor:GetSequence()
		if anchor:IsLocation(LOCATION_MZONE) and seq<=6 then
			mz=mz|(1<<seq)
		elseif anchor:IsLocation(LOCATION_SZONE) and seq<=4 then
			sz=sz|(1<<seq)
		end
	end
	return mz|(sz<<8)
end

function s.fxclearcon(e,tp,eg,ep,ev,re,r,rp)
	--The equipped monster is gone, so the disable went with it: drop the wash.
	local eq=e:GetLabelObject()
	if not eq or not eq:IsOnField() then return true end
	--Otherwise hold through THIS turn's End Phase and clear at the next one,
	--which is where e3/e4 reset. The registering turn is the label's high half.
	return Duel.GetTurnCount()>(e:GetLabel()>>16)
end

function s.fxclear(e,tp,eg,ep,ev,re,r,rp)
	--Low 16 bits only: the high half is the turn stamp, not part of the mask.
	Duel.Hint(HINT_ZONE,1-tp,ZoneFX(ZONEFX_CLEAR,e:GetLabel()&0xFFFF))
end
