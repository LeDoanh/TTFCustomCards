--Automemory Violet - Meaning of Love
local s,id=GetID()
function s.initial_effect(c)
	--Fusion Material & Contact Fusion Summon
	c:EnableReviveLimit()
	Fusion.AddProcMix(c,true,true,s.matfilter)
	Fusion.AddContactProc(c,s.contactfil,s.contactop,s.splimit,s.contactcon)
	--Set or add up to 2 "Automemory" Spells from GY
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(2,id)
	e1:SetTarget(s.settg)
	e1:SetOperation(s.setop)
	c:RegisterEffect(e1)
	--Banish 1 card from opponent's field or GY if a Spell is activated
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(2,id+100)
	e2:SetCondition(s.rmcon)
	e2:SetTarget(s.rmtg)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
	--Global Spell activation counter
	aux.GlobalCheck(s,function()
		s.spell_count={[0]=0,[1]=0}
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_CHAINING)
		ge1:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
			if re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_SPELL) then
				s.spell_count[rp]=s.spell_count[rp]+1
			end
		end)
		Duel.RegisterEffect(ge1,0)
		local ge2=Effect.CreateEffect(c)
		ge2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge2:SetCode(EVENT_CHAIN_NEGATED)
		ge2:SetOperation(function(e,tp,eg,ep,ev,re,r,rp)
			if re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_SPELL) then
				s.spell_count[rp]=math.max(0,s.spell_count[rp]-1)
			end
		end)
		Duel.RegisterEffect(ge2,0)
		local ge3=Effect.CreateEffect(c)
		ge3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge3:SetCode(EVENT_PHASE_START+PHASE_DRAW)
		ge3:SetOperation(function()
			s.spell_count[0]=0
			s.spell_count[1]=0
		end)
		Duel.RegisterEffect(ge3,0)
	end)
end
s.listed_series={0x279}
function s.matfilter(c,fc,sumtype,tp)
	return c:IsLevel(4) and c:IsSetCard(0x279,fc,sumtype,tp)
end
function s.contactfil(tp)
	return Duel.GetMatchingGroup(Card.IsAbleToGraveAsCost,tp,LOCATION_MZONE,0,nil)
end
function s.contactop(g,tp)
	Duel.SendtoGrave(g,REASON_COST+REASON_MATERIAL)
end
function s.splimit(e,se,sp,st)
	return e:GetHandler():GetLocation()~=LOCATION_EXTRA or (se and se:GetHandler():IsSetCard(0x279))
end
function s.contactcon(e)
	return s.spell_count[e:GetHandlerPlayer()]>=3
end
function s.gyfilter(c,e,tp)
	return c:IsSetCard(0x279) and c:IsType(TYPE_SPELL) and c:IsCanBeEffectTarget(e)
		and (c:IsSSetable() or c:IsAbleToHand())
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	local g=Duel.GetMatchingGroup(s.gyfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
	if chk==0 then return #g>0 end
	local sg=aux.SelectUnselectGroup(g,e,tp,1,2,aux.dncheck,1,tp,HINTMSG_TARGET)
	Duel.SetTargetCard(sg)
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,sg,#sg,0,0)
	Duel.SetPossibleOperationInfo(0,CATEGORY_TOHAND,sg,1,0,0)
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local g=Duel.GetTargetCards(e)
	if #g==0 then return end
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if #g==1 then
		local tc=g:GetFirst()
		local b1=ft>0 and tc:IsSSetable()
		local b2=tc:IsAbleToHand()
		if b1 and b2 then
			local op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
			if op==0 then
				Duel.SSet(tp,tc)
			else
				Duel.SendtoHand(tc,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,tc)
			end
		elseif b1 then
			Duel.SSet(tp,tc)
		elseif b2 then
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
			Duel.ConfirmCards(1-tp,tc)
		end
	else
		local can_set_both=(ft>=2 and g:FilterCount(Card.IsSSetable,nil)==2)
		local can_mix=(ft>=1 and g:IsExists(function(c) return c:IsAbleToHand() and g:IsExists(Card.IsSSetable,1,c) end,1,nil))
		local op=0
		if can_set_both and can_mix then
			op=Duel.SelectOption(tp,aux.Stringid(id,2),aux.Stringid(id,3))
		elseif can_set_both then
			op=0
		elseif can_mix then
			op=1
		else
			local sg=g:Filter(Card.IsSSetable,nil)
			if #sg>0 and ft>0 then
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
				Duel.SSet(tp,sg:Select(tp,1,math.min(ft,#sg),nil))
			end
			return
		end
		if op==0 then
			Duel.SSet(tp,g)
		else
			Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,4))
			local hg=g:FilterSelect(tp,function(c) return c:IsAbleToHand() and g:IsExists(Card.IsSSetable,1,c) end,1,1,nil)
			local hc=hg:GetFirst()
			local sc=(g-hg):GetFirst()
			if hc then
				Duel.SendtoHand(hc,nil,REASON_EFFECT)
				Duel.ConfirmCards(1-tp,hc)
			end
			if sc and sc:IsSSetable() then
				Duel.SSet(tp,sc)
			end
		end
	end
end
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_SPELL)
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_ONFIELD+LOCATION_GRAVE)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(Card.IsAbleToRemove),tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,1,1,nil)
	if #g>0 then
		Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	end
end