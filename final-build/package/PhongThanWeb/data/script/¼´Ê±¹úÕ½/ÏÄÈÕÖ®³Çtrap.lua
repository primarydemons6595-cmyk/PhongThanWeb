--description: SuperTrap
--author: yichuan
--date: 2004/6/29

function main(sel)
			Say(10286,10,"Sïng Thµnh ®¹i doanh/ccdy","Ngäc H­ cung/yxg","Xi V­u mé/cym","TriÒu Ca/cg","T©y Kú/xq","Phong ThÇn ®µi/fst","Diªu Tr×/yc","ChiÕn tr­êng ViÔn Cæ/ygzc","Thanh §ång s¬n/v58","Tr­ Lung Thµnh tr¹i/v100")
end;


function ccdy()--³ç³Ç
		if ( GetMorphType()==364)or(IsPlayerInsideWeapon(PlayerIndex)>0)then          --Éæ¼°ÈÎÎñ£¬ÓÐµÄ±äÉí×´Ì¬Ö»ÄÜ¿¿ÈÎÎñ½â³ý£¬¹ý³ÌÖÐ²»¿ÉÊ¹ÓÃ´«ËÍ
				Msg2Player("ë tr¹ng th¸i nµy kh«ng thÓ chuyÓn tiÕp")
				CloseDialog()
		elseif(GetCash()>=200)then

				local i=random(1,3)
				if ( i==1)then
						NewWorld(2,1608,3196)
				end;
				if(i==2)then
						NewWorld(2,1591,3165)
				end;
				if(i==3)then
						NewWorld(2,1623,3213)
				end;
				Pay(200)
				CloseDialog()
		else
				Talk(1,"no",10624)
		end;

end;

function yxg()--ÓñÐé¹¬
		if ( GetMorphType()==364)or(IsPlayerInsideWeapon(PlayerIndex)>0)then          --Éæ¼°ÈÎÎñ£¬ÓÐµÄ±äÉí×´Ì¬Ö»ÄÜ¿¿ÈÎÎñ½â³ý£¬¹ý³ÌÖÐ²»¿ÉÊ¹ÓÃ´«ËÍ
				Msg2Player("ë tr¹ng th¸i nµy kh«ng thÓ chuyÓn tiÕp")
				CloseDialog()
		elseif(GetCash()>=200)then
				local i=random(1,3)
				if ( i==1)then
						NewWorld(3,1692,3138)
				end;
				if(i==2)then
						NewWorld(3,1689,3153)
				end;
				if(i==3)then
						NewWorld(3,1710,3110)
				end;
				Pay(200)
				CloseDialog()
		else
				Talk(1,"no",10624)
		end;
end;

function cym()--ò¿ÓÈÄ¹
		if ( GetMorphType()==364)or(IsPlayerInsideWeapon(PlayerIndex)>0)then          --Éæ¼°ÈÎÎñ£¬ÓÐµÄ±äÉí×´Ì¬Ö»ÄÜ¿¿ÈÎÎñ½â³ý£¬¹ý³ÌÖÐ²»¿ÉÊ¹ÓÃ´«ËÍ
				Msg2Player("ë tr¹ng th¸i nµy kh«ng thÓ chuyÓn tiÕp")
				CloseDialog()
		elseif(GetCash()>=200)then
				local i=random(1,3)
				if ( i==1)then
						NewWorld(4,1573,3229)
				end;
				if(i==2)then
						NewWorld(4,1554,3227)
				end;
				if(i==3)then
						NewWorld(4,1573,3262)
				end;
				Pay(200)
				CloseDialog()
		else
				Talk(1,"no",10624)
		end;
end;

function  cg()--³¯¸è
		if ( GetMorphType()==364)or(IsPlayerInsideWeapon(PlayerIndex)>0)then          --Éæ¼°ÈÎÎñ£¬ÓÐµÄ±äÉí×´Ì¬Ö»ÄÜ¿¿ÈÎÎñ½â³ý£¬¹ý³ÌÖÐ²»¿ÉÊ¹ÓÃ´«ËÍ
				Msg2Player("ë tr¹ng th¸i nµy kh«ng thÓ chuyÓn tiÕp")
				CloseDialog()
		elseif(GetCash()>=200)then
				local i=random(1,3)
				if ( i==1)then
						NewWorld(21,1723,3075)
				end;
				if(i==2)then
						NewWorld(21,1735,3027)
				end;
				if(i==3)then
						NewWorld(21,1725,3106)
				end;
				Pay(200)
				CloseDialog()
		else
				Talk(1,"no",10624)
		end;
end;

function  xq()--Î÷áª
		if ( GetMorphType()==364)or(IsPlayerInsideWeapon(PlayerIndex)>0)then          --Éæ¼°ÈÎÎñ£¬ÓÐµÄ±äÉí×´Ì¬Ö»ÄÜ¿¿ÈÎÎñ½â³ý£¬¹ý³ÌÖÐ²»¿ÉÊ¹ÓÃ´«ËÍ
				Msg2Player("ë tr¹ng th¸i nµy kh«ng thÓ chuyÓn tiÕp")
				CloseDialog()
		elseif(GetCash()>=200)then
				local i=random(1,3)
				if ( i==1)then
						NewWorld(20,1452,3086)
				end;
				if(i==2)then
						NewWorld(20,1437,3093)
				end;
				if(i==3)then
						NewWorld(20,1470,3106)
				end;
				Pay(200)
				CloseDialog()
		else
				Talk(1,"no",10624)
		end;
end;

function fst()--·âÉñÌ¨
		if ( GetMorphType()==364)or(IsPlayerInsideWeapon(PlayerIndex)>0)then          --Éæ¼°ÈÎÎñ£¬ÓÐµÄ±äÉí×´Ì¬Ö»ÄÜ¿¿ÈÎÎñ½â³ý£¬¹ý³ÌÖÐ²»¿ÉÊ¹ÓÃ´«ËÍ
				Msg2Player("ë tr¹ng th¸i nµy kh«ng thÓ chuyÓn tiÕp")
				CloseDialog()
		elseif(GetCash()>=200)then
				local i=random(1,3)
				if ( i==1)then
						NewWorld(1,1536,3254)
				end;
				if(i==2)then
						NewWorld(1,1523,3241)
				end;
				if(i==3)then
						NewWorld(1,1549,3269)
				end;
				Pay(200)
				CloseDialog()
		else
				Talk(1,"no",10624)
		end;
end;

function yc()--Ñþ³Ø
		if ( GetMorphType()==364)or(IsPlayerInsideWeapon(PlayerIndex)>0)then          --Éæ¼°ÈÎÎñ£¬ÓÐµÄ±äÉí×´Ì¬Ö»ÄÜ¿¿ÈÎÎñ½â³ý£¬¹ý³ÌÖÐ²»¿ÉÊ¹ÓÃ´«ËÍ
				Msg2Player("ë tr¹ng th¸i nµy kh«ng thÓ chuyÓn tiÕp")
				CloseDialog()
		elseif(GetCash()>=200)then
				local i=random(1,3)
				if ( i==1)then
						NewWorld(52,1541,3190)
				end;
				if(i==2)then
						NewWorld(52,1556,3202)
				end;
				if(i==3)then
						NewWorld(52,1540,3205)
				end;
				Pay(200)
				CloseDialog()
		else
				Talk(1,"no",10624)
		end;
end;

function ygzc()--Ô¶¹ÅÕ½³¡
		if ( GetMorphType()==364)or(IsPlayerInsideWeapon(PlayerIndex)>0)then          --Éæ¼°ÈÎÎñ£¬ÓÐµÄ±äÉí×´Ì¬Ö»ÄÜ¿¿ÈÎÎñ½â³ý£¬¹ý³ÌÖÐ²»¿ÉÊ¹ÓÃ´«ËÍ
				Msg2Player("ë tr¹ng th¸i nµy kh«ng thÓ chuyÓn tiÕp")
				CloseDialog()
		elseif(GetCamp()==0)then
				Msg2Player("T©n thñ kh«ng thÓ vµo ViÔn Cæ")
				CloseDialog()
		elseif(GetCash()>=200)then
				NewWorld(64,1600,3238)
				SetFightState(0)
				SetRevPos(64,215)
				Pay(200)
				Msg2Player("B¹n ®· thiÕt lËp ®iÓm trïng sinh t¹i ViÔn Cæ")
				CloseDialog()
		else
				Talk(1,"no",10624)
		end;
end;

function   no()
		CloseDialog()
end;

function  v58()--ÇàÍ­É½
		if ( GetMorphType()==364)or(IsPlayerInsideWeapon(PlayerIndex)>0)then          --Éæ¼°ÈÎÎñ£¬ÓÐµÄ±äÉí×´Ì¬Ö»ÄÜ¿¿ÈÎÎñ½â³ý£¬¹ý³ÌÖÐ²»¿ÉÊ¹ÓÃ´«ËÍ
				Msg2Player("ë tr¹ng th¸i nµy kh«ng thÓ chuyÓn tiÕp")
				CloseDialog()
		elseif(GetCash()>=200)then
				local i=random(1,3)
				if ( i==1)then
						NewWorld(57,1608,3094)
				end;
				if(i==2)then
						NewWorld(57,1609,3075)
				end;
				if(i==3)then
						NewWorld(57,1604,3115)
				end;
				Pay(200)
				CloseDialog()
		else
				Talk(1,"no",10624)
		end;
end;

function  v2()--Î´À´³¯¸è
         if ( GetMorphType()==364)or(IsPlayerInsideWeapon(PlayerIndex)>0)then          --Éæ¼°ÈÎÎñ£¬ÓÐµÄ±äÉí×´Ì¬Ö»ÄÜ¿¿ÈÎÎñ½â³ý£¬¹ý³ÌÖÐ²»¿ÉÊ¹ÓÃ´«ËÍ
				Msg2Player("ë tr¹ng th¸i nµy kh«ng thÓ chuyÓn tiÕp")
				CloseDialog()
		elseif(GetCash()>=200)then
				NewWorld(63,1506,3298)
				SetFightState(1)
				Pay(200)
				CloseDialog()
		else
				Talk(1,"no",10624)
		end;
end;

function  v3()--Î´À´ÓñÐé¹¬
		if ( GetMorphType()==364)or(IsPlayerInsideWeapon(PlayerIndex)>0)then          --Éæ¼°ÈÎÎñ£¬ÓÐµÄ±äÉí×´Ì¬Ö»ÄÜ¿¿ÈÎÎñ½â³ý£¬¹ý³ÌÖÐ²»¿ÉÊ¹ÓÃ´«ËÍ
				Msg2Player("ë tr¹ng th¸i nµy kh«ng thÓ chuyÓn tiÕp")
				CloseDialog()
		elseif(GetCash()>=200)then
				NewWorld(62,1627,3322)
				SetFightState(1)
				Pay(200)
				CloseDialog()
		else
				Talk(1,"no",10624)
		end;
end;

function  v4()--¹ýÈ¥ÓñÐé¹¬
         if ( GetMorphType()==364)or(IsPlayerInsideWeapon(PlayerIndex)>0)then          --Éæ¼°ÈÎÎñ£¬ÓÐµÄ±äÉí×´Ì¬Ö»ÄÜ¿¿ÈÎÎñ½â³ý£¬¹ý³ÌÖÐ²»¿ÉÊ¹ÓÃ´«ËÍ
				Msg2Player("ë tr¹ng th¸i nµy kh«ng thÓ chuyÓn tiÕp")
				CloseDialog()
		elseif(GetCash()>=200)then
				NewWorld(61,1597,3333)
				SetFightState(1)
				Pay(200)
				CloseDialog()
		else
				Talk(1,"no",10624)
		end;
end;

function v100()--ÖíÁý³ÇÕ¯
		if(GetLevel()<30)then
					if ( GetMorphType()==364)or(IsPlayerInsideWeapon(PlayerIndex)>0)then          --Éæ¼°ÈÎÎñ£¬ÓÐµÄ±äÉí×´Ì¬Ö»ÄÜ¿¿ÈÎÎñ½â³ý£¬¹ý³ÌÖÐ²»¿ÉÊ¹ÓÃ´«ËÍ
							Msg2Player("ë tr¹ng th¸i nµy kh«ng thÓ chuyÓn tiÕp")
							CloseDialog()
					elseif(GetCash()>=200)then
							NewWorld(66,1545,3348)
							Pay(200)
							CloseDialog()
					else
							Talk(1,"no",10624)
					end;
		else
					Talk(1,"no","§¼ng cÊp cña b¹n ®· h¬n cÊp 30 kh«ng thÓ vµo Tr­ Lung Thµnh tr¹i.")
		end;
end;
