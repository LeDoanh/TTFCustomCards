--Castle of Dreams - Fall
local s,id=GetID()
function s.initial_effect(c)
	--Opponent sends cards to GY, then optionally place 1 Field Spell
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E)
	e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	--Track opponent's Special Summons from Deck/Extra Deck
	aux.GlobalCheck(s,function()
		s[0]=0
		s[1]=0
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_SPSUMMON_SUCCESS)
		ge1:SetOperation(s.checkop)
		Duel.RegisterEffect(ge1,0)
		aux.AddValuesReset(function()
			s[0]=0
			s[1]=0
		end)
	end)
end
s.listed_series={0x1922}
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	for tc in aux.Next(eg) do
		if tc:IsSummonLocation(LOCATION_DECK+LOCATION_EXTRA) then
			local p=tc:GetSummonPlayer()
			s[p]=s[p]+1
		end
	end
end
function s.fsfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1922) and c:IsFieldSpell()
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	return s[1-tp]>=3 and Duel.IsExistingMatchingCard(s.fsfilter,tp,LOCATION_FZONE,0,1,nil)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=Duel.GetFieldGroupCount(1-tp,LOCATION_GRAVE,0)
	local g=Duel.GetMatchingGroup(Card.IsAbleToGrave,1-tp,LOCATION_HAND+LOCATION_EXTRA,0,nil)
	if chk==0 then return ct>0 and #g>=ct end
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,ct,1-tp,LOCATION_HAND+LOCATION_EXTRA)
end
function s.plfilter(c,tp)
	return c:IsFieldSpell() and c:IsFaceupEx() and not c:IsForbidden() and c:CheckUniqueOnField(tp)
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local ct=Duel.GetFieldGroupCount(1-tp,LOCATION_GRAVE,0)
	local g=Duel.GetMatchingGroup(Card.IsAbleToGrave,1-tp,LOCATION_HAND+LOCATION_EXTRA,0,nil)
	if ct>0 and #g>=ct then
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_TOGRAVE)
		local sg=g:Select(1-tp,ct,ct,nil)
		if Duel.SendtoGrave(sg,REASON_EFFECT)>0 then
			local fg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.plfilter),tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,nil,tp)
			if #fg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then
				Duel.BreakEffect()
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)
				local fc=fg:Select(tp,1,1,nil):GetFirst()
				local ofc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
				if ofc then
					Duel.SendtoGrave(ofc,REASON_RULE)
					Duel.BreakEffect()
				end
				Duel.MoveToField(fc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
			end
		end
	end
end