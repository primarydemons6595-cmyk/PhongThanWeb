--Trap ÕÚœ…’Û∑Á-…Ò√ÿ«¯”Ú1
--TrapID£∫195
--Update: yujin(2005-03-23)

function main(sel)
	if((HaveNormalItem(3,66,0,0)>=1)and(HaveNormalItem(3,67,0,0)>=1)and(HaveNormalItem(3,68,0,0)>=1)and(HaveNormalItem(3,69,0,0)>=1))then
		Msg2Player("ß∑ Æ’n Th«n B› TrÀn ßi”m")
		SetPos(1699,3016);
		SetFightState(1)
		DelNormalItem(3,66,0,0)
		DelNormalItem(3,67,0,0)
		DelNormalItem(3,68,0,0)
		DelNormalItem(3,69,0,0)
	elseif(GetBit(GetTask(404),1)==1)then
		Msg2Player("ß∑ Æ’n Th«n B› TrÀn ßi”m")
		SetPos(1699,3016);
		SetFightState(1)
	end;
end;
