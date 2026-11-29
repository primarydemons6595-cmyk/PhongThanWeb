-- Blaze GM functions define
-- Created in 2004-07-02
-- by Cooler liuyujun@263.net

function GM_AddLevel(nLevel)
   for i=1, nLevel do
      nNextLevelExp = GetNextExp()
      AddExp(nNextLevelExp, 0, 0)
   end
end

function GM_SuperMan()
	local FState;
	FState=GetFightState()
	GM_SetFightState(1)
	GM_AddMaxLevel()
	GM_SetFightState(Fstate)
	GM_AddMoney(100000000)
	GM_AddCredit(10000)
	GM_AddWeightMax(2000)
	GM_AddItem(3,58,0,0,1)
	GM_AddItem(3,59,0,0,1)
	GM_AddItem(3,60,0,0,1)
	GM_AddItem(3,61,0,0,1)
	GM_AddItem(3,62,0,0,1)
	GM_AddItem(3,63,0,0,1)
	GM_AddItem(3,64,0,0,1)
	GM_AddItem(3,65,0,0,1)
	for i=1,10 do
		GM_AddItem(1,6,0,0,1)
	end;

	local UserType=GetPlayerType()
	if (UserType==0) then
		GM_AddItem(0,2,3,0,9)
		GM_AddItem(0,9,3,0,9)
		GM_AddItem(0,7,3,0,9)
		GM_AddItem(0,5,3,0,9)
		GM_AddItem(0,6,3,0,9)
		GM_AddItem(0,0,5,0,10)
		GM_AddItem(0,0,4,0,10)
		GM_AddItem(0,10,0,0,60)
		for i=1,6 do
			GM_ActiveAllSkill()
			GM_AddAllSkillMaxLevel()
		end;
	elseif(UserType==1)then
		GM_AddItem(0,2,4,0,9)
		GM_AddItem(0,9,4,0,9)
		GM_AddItem(0,7,4,0,9)
		GM_AddItem(0,5,4,0,9)
		GM_AddItem(0,6,4,0,9)
		GM_AddItem(0,0,6,0,10)
		GM_AddItem(0,10,0,0,90)
		for i=1,6 do
			GM_ActiveAllSkill()
			GM_AddAllSkillMaxLevel()
		end;
	elseif(UserType==2)then
		GM_AddItem(0,2,5,0,9)
		GM_AddItem(0,9,5,0,9)
		GM_AddItem(0,7,5,0,9)
		GM_AddItem(0,5,5,0,9)
		GM_AddItem(0,6,5,0,9)
		GM_AddItem(0,0,7,0,10)
		GM_AddItem(0,10,0,0,120)
		for i=1,9 do
			GM_ActiveAllSkill()
			GM_AddAllSkillMaxLevel()
		end;
	end;
end

function GM_AddMaxLevel()
   -- by default max level means level 120
   nCurLevel = GetLevel()
   nAddLevel = 100 - nCurLevel
   GM_AddLevel(nAddLevel)
end

function GM_AddMoney(nMoney)
   Earn(nMoney)
end

function GM_AddItem(nItemClass, nDetailType, nParticualrType, nItemAttribute, nLevel)
   AddNormalItem(nItemClass, nDetailType, nParticualrType, nLevel, nItemAttribute, 0)
end

function GM_AddItem2(nItemClass, nDetailType, nParticualrType, nLevel, nRand, nLevelupTime)
   AddNormalItem2(nItemClass, nDetailType, nParticualrType, nLevel, nRand, nLevelupTime)
end

function GM_AddItemDur(nItemClass, nDetailType, nParticualrType, nLevel, nRand, nDur)
   AddItemDur(nItemClass, nDetailType, nParticualrType, nLevel, nRand, nDur)
end

function GM_NewWorld(nWorldID, nWorldPosX, nWorldPosY)
   NewWorld(nWorldID, nWorldPosX, nWorldPosY)
end

function GM_ActiveSkill(nSkillID)
   ActiveSkill(nSkillID)
end

function GM_ActiveAllSkill()
   ActiveAllSkill()
end

function GM_AddSkillLevel(nSkillID, nLevel)
   AddSkillLevel(nSkillID, nLevel)
end

function GM_AddSkillMaxLevel(nSkillID)
   AddSkillMaxLevel(nSkillID)
end

function GM_AddAllSkillMaxLevel()
   AddAllSkillMaxLevel()
end

function GM_Msg2Player(strMsg)
   Msg2Player(strMsg)
end

function GM_Msg(strMsg)
   Msg2Player(strMsg)
end

function GM_GetWorldPos()
   w,x,y = GetWorldPos()
   return "GM_NewWorld("..w..","..x..","..y..")"
end

function GM_GetWorldPos2()
   w,x,y = GetWorldPos()
   Msg2Player(w..","..x..","..y)
end

function GM_OpenBox(pageCount)
   OpenBox(pageCount)
end

function GM_AddCredit(nAddPoint)
   AddCredit(nAddPoint)
end

function GM_DecCredit(nDecPoint)
   DecCredit(nDecPoint)
end

function GM_SetFightState(nState)
   SetFightState(nState)
end

function GM_GetTask(nTaskPoint)
	GetTask(nTaskPoint)
end

function GM_GetTask2(nTaskPoint)
	Msg2Player(GetTask(nTaskPoint))
end

function GM_SetTask(nTaskPont,nVar)
    SetTask(nTaskPont,nVar)
end

function GM_AddGlobalCountNews(strNews,nVar)
    AddGlobalCountNews(strNews,nVar)
end

--function GM_SetCurCamp(nVar)
--    SetCurCamp(nVar)
--end

function GM_SetCamp(nVar)
    SetCamp(nVar)
end

function GM_LottoMustWin(bMustWin, uWinLevel)
	LottoMustWin(bMustWin, uWinLevel)
end

function GM_AddWeightMax(nWeight)
	AddWeightMax(nWeight)
end

function GM_SetPK(nPK)
	SetPK(nPK)
end

function GM_SetCityBloom(nBloom)
	SetCityBloom(nBloom)
end

function GM_DeleteCity(nCityID)
	DeleteCity(nCityID)
end

function GM_SetCityAddExp(nAdd)
	SwitchCityAddExpState(nAdd)
end