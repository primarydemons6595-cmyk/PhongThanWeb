--description: Ëæ»úÊ¿±ø
--author: yichuan
--date: 2004/6/29

function main(sel)
		UTask_14=GetTask(24);
		UTask_cishu1=GetTask(105);      --¼ÇÂ¼×öÈÎÎñµÄ´ÎÊı
		UTask_bianliang1=GetTask(106); --ÒÔ´ËÇø±ğÃ¿´ÎÈÎÎñËùĞèµÄÔ­ÁÏÖÖÀà
		if(UTask_cishu1==200)then
				Say("Ng­¬i ®· gióp ta nhiÒu viÖc! Cã mãn quµ xem nh­ b¸o ®¸p.",0)
				Earn(50000)
				Msg2Player("Gióp ®ì binh sÜ nhËn ®­îc sè tiÒn lín.")
				AddNote("Gióp ®ì binh sÜ nhËn ®­îc sè tiÒn lín.")
				SetTask(105,0)
		elseif(UTask_14==6)and(HaveNormalItem(3,UTask_bianliang1-1,0,0)>=10)then
				for i=1,10 do
					DelNormalItem(3,UTask_bianliang1-1,0,0)
				end;
				UTask_cishu1=UTask_cishu1+1
				Earn(200)
				SetTask(24,5)	
		elseif(UTask_14==5) and (HaveEventItem(25)==1)then
				j=random(1,3);
				if(j==3)then
					w="Linh chi"
				elseif(j==2)then
					w="L­u huúnh"
				elseif(j==1)then
					w="Thñy tinh"
				end;
				Say("Ng­¬i mau gióp ta t×m 10 <color=red>"..w.."<color> vÒ ®­a cho bÊt kú ai trong huynh ®Ö ta lµ ®­îc",0)
				Msg2Player("Gióp binh sÜ t×m nguyªn liÖu.")
				AddNote("Gióp binh sÜ t×m nguyªn liÖu.")
				SetTask(24,6)
				SetTask(106,j)
		else
				Say("VŞ ®¹i ca nµy ®ang mÖt mâi qu¸! Ta kh«ng nªn quÊy rèi!",0)
		end;
end;
