local s,id=GetID()
local SET_DOGMATIKA = 0x145

function s.initial_effect(c)
	--Activate
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	--Can be activated the turn it was Set
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e1:SetCondition(s.actcon)
	c:RegisterEffect(e1)
	--Check if Set by a "Dogmatika" card effect
	local e1a=Effect.CreateEffect(c)
	e1a:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1a:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1a:SetCode(EVENT_SSET)
	e1a:SetOperation(s.setop)
	c:RegisterEffect(e1a)
	--(1) Opponent's monsters with Level >= your Extra Deck count cannot attack or activate effects
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_ATTACK)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetTarget(s.locktg)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_CANNOT_TRIGGER)
	c:RegisterEffect(e3)
	--(2) Tribute 1 "Dogmatika" monster to Add or Special Summon
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,0))
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetRange(LOCATION_SZONE)
	e4:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e4:SetCountLimit(1,id)
	e4:SetCost(s.cost)
	e4:SetTarget(s.target)
	e4:SetOperation(s.operation)
	c:RegisterEffect(e4)
end
s.listed_series={SET_DOGMATIKA}

--Nhận diện bài "Dogmatika"
function s.is_dogmatika(c)
	return c:IsSetCard(SET_DOGMATIKA) or c:IsCode(90600137,90600138)
end

--Check condition for activating the turn it was Set
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	if re and s.is_dogmatika(re:GetHandler()) then
		e:GetHandler():RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	end
end
function s.exfilter(c)
	return c:IsFaceup() and c:IsAttackAbove(2500) and c:IsSummonLocation(LOCATION_EXTRA)
end
function s.actcon(e)
	local c=e:GetHandler()
	return c:HasFlagEffect(id) or Duel.IsExistingMatchingCard(s.exfilter,0,LOCATION_MZONE,LOCATION_MZONE,1,nil)
end

--(1) Floodgate target: Level >= Extra Deck count
function s.locktg(e,c)
	local tp=e:GetHandlerPlayer()
	local ct=Duel.GetFieldGroupCount(tp,LOCATION_EXTRA,0)
	return c:HasLevel() and c:GetLevel()>=ct
end

--(2) Tribute cost & two options
function s.costfilter(c,tp,ft)
	return s.is_dogmatika(c) and (c:IsControler(tp) or c:IsFaceup())
		and (Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,c)
		or (ft>0 or c:GetSequence()<5) and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp,c))
end
function s.thfilter(c,rc)
	return s.is_dogmatika(c) and c:IsMonster() and not c:IsCode(rc:GetCode()) and c:IsAbleToHand()
end
function s.spfilter(c,e,tp,rc)
	return c:IsMonster() and not c:IsCode(rc:GetCode())
		and c:GetAttack()>=0 and c:GetAttack()==c:GetDefense()
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if chk==0 then return Duel.CheckReleaseGroupCost(tp,s.costfilter,1,false,nil,nil,tp,ft) end
	local g=Duel.SelectReleaseGroupCost(tp,s.costfilter,1,1,false,nil,nil,tp,ft)
	e:SetLabel(g:GetFirst():GetCode())
	Duel.Release(g,REASON_COST)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local code=e:GetLabel()
	local b1=Duel.IsExistingMatchingCard(function(c) return s.is_dogmatika(c) and c:IsMonster() and not c:IsCode(code) and c:IsAbleToHand() end,tp,LOCATION_DECK,0,1,nil)
	local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(function(c) return c:IsMonster() and not c:IsCode(code) and c:GetAttack()>=0 and c:GetAttack()==c:GetDefense() and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_DECK,0,1,nil)
	local op=Duel.SelectEffect(tp,
		{b1,aux.Stringid(id,1)},
		{b2,aux.Stringid(id,2)})
	e:SetLabel(op,code)
	if op==1 then
		e:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	else
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
	end
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local op,code=e:GetLabel()
	if op==1 then
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
		local g=Duel.SelectMatchingCard(tp,function(c) return s.is_dogmatika(c) and c:IsMonster() and not c:IsCode(code) and c:IsAbleToHand() end,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,g)
		end
	elseif op==2 then
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
		local g=Duel.SelectMatchingCard(tp,function(c) return c:IsMonster() and not c:IsCode(code) and c:GetAttack()>=0 and c:GetAttack()==c:GetDefense() and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end,tp,LOCATION_DECK,0,1,1,nil)
		if #g>0 then
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end