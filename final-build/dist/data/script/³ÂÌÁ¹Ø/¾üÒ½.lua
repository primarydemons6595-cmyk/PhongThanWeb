--description: Ò½Éú
--author: yichuan
--date: 2004/5/12

function main(sel)
		if (GetPlayerType() == 0) then
				Say("Ta cã thÓ gióp g× cho ng­¬i?",3,"TrÞ th­¬ng/yes_1","Mua/yes_2","KÕt thóc ®èi tho¹i/no")
		end;
end;

function yes_1()
	if (GetLevel()>=10)then
		Say("GÆp ta th× th­¬ng tÝch nµo còng kh«ng ®¸ng ng¹i, cã muèn ch÷a trÞ kh«ng?",2,"cÇn ("..GetLevel()*GetLevel()..")/yes_4","KÕt thóc ®èi tho¹i/no")
	else
		Say("VÕt th­¬ng kh¸ nÆng ®Ó ta gióp ng­¬i ch÷a trÞ.",1,"§a t¹ ®¹i phu/yes_3")
	end;
end;

function yes_2()
	Sale(11);  			--µ¯³ö½»Ò×¿ò
end;

function yes_3()
	RestoreLife()
	RestoreMana()
	Msg2Player("Sinh lùc vµ néi lùc cña b¹n ®· hoµn toµn håi phôc.")
end;

function yes_4()
	if(GetCash()>=GetLevel()*GetLevel())then
		RestoreLife()
		RestoreMana()
		Pay(GetLevel()*GetLevel())
		Msg2Player("Sinh lùc vµ néi lùc cña b¹n ®· hoµn toµn håi phôc.")
	else
		Say("Cã tiÒn råi h·y quay l¹i!",0)
	end;
end;

function no()
end;
