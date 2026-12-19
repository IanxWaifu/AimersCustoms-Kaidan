--Sylvestrie - The Vile Verdantine
local s,id=GetID()
Duel.LoadScript('AimersAux.lua')
function s.initial_effect(c)
	c:EnableReviveLimit()
	--Fusion Summon procedure
	Fusion.AddProcMix(c,true,true,s.matfilter1,s.matfilter2)
	--Name becomes Zorga (while on field or in GY)
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_ADD_CODE)
	e0:SetCondition(s.namecon)
	e0:SetValue(999415)
	c:RegisterEffect(e0)
	--Fusion Summon effect: destroy + negate
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.fuscon)
	e1:SetCost(s.fuscost)
	e1:SetTarget(s.fustg)
	e1:SetOperation(s.fusop)
	c:RegisterEffect(e1)
	--Main Phase Special Summon effect
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,{id,1})
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end

s.listed_names={999415}
s.listed_series={SET_SYLVESTRIE,SET_NECROTIC}

--Fusion material filters
function s.matfilter1(c,fc,sub1,sub2)
	return (c:IsType(TYPE_RITUAL) or c:IsCode(999415))
end

function s.matfilter2(c,fc,sub1,sub2)
	return c:IsType(TYPE_FUSION)
end

--Name condition
function s.namecon(e)
	return e:GetHandler():IsLocation(LOCATION_MZONE+LOCATION_GRAVE)
end

--Fusion Summon Effect
function s.fuscon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_FUSION)
end

function s.fuscost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	--Send top 3 from both decks to GY
	local g1=Duel.GetDecktopGroup(tp,3)
	Duel.SendtoGrave(g1,REASON_COST)
	local g2=Duel.GetDecktopGroup(1-tp,3)
	Duel.SendtoGrave(g2,REASON_COST)
end

function s.fustg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsDestructable),tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
	end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,1,0,LOCATION_ONFIELD)
end

function s.fusop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	--Destroy 1 face-up card
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
	local sg=Duel.SelectMatchingCard(tp,aux.FaceupFilter(Card.IsDestructable),tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	if #sg>0 then
		local destroyedCard=sg:GetFirst()
		local destroyedSeq=destroyedCard:GetSequence()
		local destroyedLoc=destroyedCard:GetLocation()
		local destroyedCon=destroyedCard:GetControler()
		Duel.Destroy(sg,REASON_EFFECT)
		--Check if opponent's material was used
		local usedOppMaterial=false
		if c:IsType(TYPE_FUSION) then
			local matGroup=c:GetMaterialCount()
			--Try to determine if opponent materials were used (simplified check)
			usedOppMaterial=c:IsHasEffect(4909014) or c:GetFlagEffect(id)>0
		end
		if usedOppMaterial and destroyedLoc==LOCATION_ONFIELD then
			--Negate all cards in same column on opponent's field
			local negate_g=Duel.GetMatchingGroup(aux.FaceupFilter(Card.IsFaceup),tp,0,LOCATION_ONFIELD,nil)
			for tc in aux.Next(negate_g) do
				if tc:GetSequence()==destroyedSeq then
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
			end
		end
	end
end

--Main Phase Special Summon Effect
function s.spfilter(c,e,tp)
	return (c:IsSetCard(SET_SYLVESTRIE) or c:IsSetCard(SET_NECROTIC)) and c:IsMonster() and not c:IsCode(id)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end

function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then 
		return (chkc:IsLocation(LOCATION_ONFIELD) and chkc:IsFaceup())
			or (chkc:IsLocation(LOCATION_GRAVE) and s.spfilter(chkc,e,tp))
	end
	if chk==0 then
		return Duel.IsExistingTarget(aux.FaceupFilter(Card.IsFaceup),tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
	end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,aux.FaceupFilter(Card.IsFaceup),tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetTargetCards(e)
	if #g~=2 then return end
	local fieldCard,gyCard
	for tc in aux.Next(g) do
		if tc:IsLocation(LOCATION_ONFIELD) then fieldCard=tc end
		if tc:IsLocation(LOCATION_GRAVE) then gyCard=tc end
	end
	if not fieldCard or not gyCard then return end
	if not fieldCard:IsRelateToEffect(e) or not fieldCard:IsFaceup() then return end
	if not gyCard:IsRelateToEffect(e) then return end
	local owner=fieldCard:GetOwner()
	if Duel.SendtoGrave(fieldCard,REASON_EFFECT)>0 then
		Duel.SpecialSummon(gyCard,0,tp,owner,false,false,POS_FACEUP)
	end
end
