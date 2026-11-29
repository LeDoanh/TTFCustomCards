--Wandering Fairy in the Castle of Dreams
local s,id=GetID()
function s.initial_effect(c)
	c:EnableReviveLimit()
	--Link Summon: 2+ monsters, including a "Castle of Dreams" Spellcaster monster
	Link.AddProcedure(c,nil,2,3,s.lcheck)
	--Unaffected by Spell/Trap effects, except "Castle of Dreams" Spell/Traps
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.efilter)
	c:RegisterEffect(e1)
	--Once per Chain: Opponent chooses 1 of 3 effects
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,0,EFFECT_COUNT_CODE_CHAIN)
	e2:SetCondition(s.chcon)
	e2:SetOperation(s.chop)
	c:RegisterEffect(e2)
	--GY Quick Effect: Return this card and 1 target to hand
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,4))
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E)
	e3:SetCountLimit(1,id)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
end
s.listed_series={0x1922}
function s.lfilter(c,lc,sumtype,tp)
	return c:IsSetCard(0x1922,lc,sumtype,tp) and c:IsRace(RACE_SPELLCASTER,lc,sumtype,tp)
end
function s.lcheck(g,lc,sumtype,tp)
	return g:IsExists(s.lfilter,1,nil,lc,sumtype,tp)
end
function s.efilter(e,te)
	return te:IsSpellTrapEffect() and not te:GetOwner():IsSetCard(0x1922)
end
function s.cfilter(c,tp)
	return c:IsSummonPlayer(1-tp) and c:IsSummonLocation(LOCATION_DECK+LOCATION_EXTRA)
end
function s.chcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
function s.spfilter(c,e,tp)
	return c:IsMonster() and c:IsFaceupEx() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.setfilter(c)
	return c:IsSpellTrap() and c:IsFaceupEx() and c:IsSSetable()
end
function s.chop(e,tp,eg,ep,ev,re,r,rp)
	local op=Duel.SelectOption(1-tp,aux.Stringid(id,1),aux.Stringid(id,2),aux.Stringid(id,3))
	if op==0 then
		--Both players can return any number of cards from hand to Deck, then draw (you to 6, opp to 3)
		for p=0,1 do
			local hg=Duel.GetFieldGroup(p,LOCATION_HAND,0)
			if #hg>0 and Duel.SelectYesNo(p,aux.Stringid(id,1)) then
				Duel.Hint(HINT_SELECTMSG,p,HINTMSG_TODECK)
				local rg=hg:Select(p,1,#hg,nil)
				Duel.SendtoDeck(rg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
			end
		end
		Duel.BreakEffect()
		local d1=6-Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)
		if d1>0 then Duel.Draw(tp,d1,REASON_EFFECT) end
		local d2=3-Duel.GetFieldGroupCount(1-tp,LOCATION_HAND,0)
		if d2>0 then Duel.Draw(1-tp,d2,REASON_EFFECT) end
	elseif op==1 then
		--Both players Special Summon 1 monster from GY/banishment, negate opponent's monster
		if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
			local g1=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil,e,tp)
			if #g1>0 then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
				local sc1=g1:Select(tp,1,1,nil)
				Duel.SpecialSummonStep(sc1:GetFirst(),0,tp,tp,false,false,POS_FACEUP)
			end
		end
		if Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0 then
			local g2=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),1-tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil,e,1-tp)
			if #g2>0 then
				Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SPSUMMON)
				local sc2=g2:Select(1-tp,1,1,nil):GetFirst()
				if Duel.SpecialSummonStep(sc2,0,1-tp,1-tp,false,false,POS_FACEUP) then
					local e1=Effect.CreateEffect(e:GetHandler())
					e1:SetType(EFFECT_TYPE_SINGLE)
					e1:SetCode(EFFECT_DISABLE)
					e1:SetReset(RESET_EVENT+RESETS_STANDARD)
					sc2:RegisterEffect(e1)
					local e2=Effect.CreateEffect(e:GetHandler())
					e2:SetType(EFFECT_TYPE_SINGLE)
					e2:SetCode(EFFECT_DISABLE_EFFECT)
					e2:SetReset(RESET_EVENT+RESETS_STANDARD)
					sc2:RegisterEffect(e2)
				end
			end
		end
		Duel.SpecialSummonComplete()
	else
		--Both players Set 1 Spell/Trap from Deck/GY/banishment
		if Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
			local g1=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.setfilter),tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
			if #g1>0 then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
				local tc1=g1:Select(tp,1,1,nil):GetFirst()
				if tc1 and Duel.SSet(tp,tc1)>0 then
					local e1=Effect.CreateEffect(e:GetHandler())
					e1:SetType(EFFECT_TYPE_SINGLE)
					e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
					e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
					e1:SetReset(RESET_EVENT+RESETS_STANDARD)
					tc1:RegisterEffect(e1)
					local e2=e1:Clone()
					e2:SetCode(EFFECT_QP_ACT_IN_SET_TURN)
					tc1:RegisterEffect(e2)
				end
			end
		end
		if Duel.GetLocationCount(1-tp,LOCATION_SZONE)>0 then
			local g2=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.setfilter),1-tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
			if #g2>0 then
				Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SET)
				local tc2=g2:Select(1-tp,1,1,nil):GetFirst()
				if tc2 and Duel.SSet(1-tp,tc2)>0 then
					local e3=Effect.CreateEffect(e:GetHandler())
					e3:SetType(EFFECT_TYPE_SINGLE)
					e3:SetCode(EFFECT_CANNOT_TRIGGER)
					e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
					tc2:RegisterEffect(e3)
				end
			end
		end
	end
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_ONFIELD+LOCATION_GRAVE) and chkc:IsAbleToHand() and chkc~=c end
	if chk==0 then return c:IsAbleToHand()
		and Duel.IsExistingTarget(Card.IsAbleToHand,tp,LOCATION_ONFIELD+LOCATION_GRAVE,LOCATION_ONFIELD+LOCATION_GRAVE,1,c) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)
	local g=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,LOCATION_ONFIELD+LOCATION_GRAVE,LOCATION_ONFIELD+LOCATION_GRAVE,1,1,c)
	g:AddCard(c)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,2,0,0)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) then
		local g=Group.FromCards(c,tc)
		Duel.SendtoHand(g,nil,REASON_EFFECT)
	end
end
```[cite: 26, 27, 28, 29, 30]