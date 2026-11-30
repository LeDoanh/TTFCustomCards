local s,id=GetID()
local CARD_ALBAZ = 68468459

function s.initial_effect(c)
	--(1) Name becomes "Fallen of Albaz" while in the hand, on the field, or in the GY
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_CHANGE_CODE)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE)
	e1:SetValue(CARD_ALBAZ)
	c:RegisterEffect(e1)
	--(2) Quick Effect: Discard 1 card or send 1 card you control to GY; Fusion Summon by banishing materials
	local params={
		fusfilter=nil,
		matfilter=s.matfilter,
		extrafil=s.fextra,
		extraop=Fusion.BanishMaterial,
		gc=Fusion.ForcedHandler
	}
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.fuscost)
	e2:SetTarget(Fusion.SummonEffTG(params))
	e2:SetOperation(Fusion.SummonEffOP(params))
	c:RegisterEffect(e2)
end
s.listed_names={CARD_ALBAZ}

--Kiểm tra lá bài có thể dùng làm nguyên liệu Fusion (trên tay, trên sân, hoặc dưới mộ)
function s.matfilter(c)
	return c:IsAbleToRemove()
end
function s.gyfilter(c)
	return c:IsMonster() and c:IsAbleToRemove()
end
function s.fextra(e,tp,mg)
	--Lấy thêm quái thú từ GY của mình và GY của đối thủ
	local g1=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.gyfilter),tp,LOCATION_GRAVE,0,nil)
	local g2=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.gyfilter),tp,0,LOCATION_GRAVE,nil)
	g1:Merge(g2)
	return g1
end

--Cost: Discard 1 card hoặc gửi 1 lá trên sân mình xuống GY (vẫn đảm bảo sau khi trả cost vẫn đủ điều kiện Fusion Summon)
function s.costfilter1(c,e,tp)
	return c:IsDiscardable()
end
function s.costfilter2(c,e,tp)
	return c:IsAbleToGraveAsCost()
end
function s.fuscost(e,tp,eg,ep,ev,re,r,rp,chk)
	local b1=Duel.IsExistingMatchingCard(s.costfilter1,tp,LOCATION_HAND,0,1,nil)
	local b2=Duel.IsExistingMatchingCard(s.costfilter2,tp,LOCATION_ONFIELD,0,1,nil)
	if chk==0 then return b1 or b2 end
	local op=Duel.SelectEffect(tp,
		{b1,aux.Stringid(id,1)},
		{b2,aux.Stringid(id,2)})
	if op==1 then
		Duel.DiscardHand(tp,s.costfilter1,1,1,REASON_COST+REASON_DISCARD)
	else
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
		local g=Duel.SelectMatchingCard(tp,s.costfilter2,tp,LOCATION_ONFIELD,0,1,1,nil)
		Duel.SendtoGrave(g,REASON_COST)
	end
end