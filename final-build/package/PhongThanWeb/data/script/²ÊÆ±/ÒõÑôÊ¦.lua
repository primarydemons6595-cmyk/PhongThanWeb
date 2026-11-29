--description: ÒõÑôÊõ--------¶Ä³¡ÀÏ°å
--date: 2004/8/4

function main()
	if (GetLevel()>=9)then
			tasks = 
			{
					 {"¢m d­¬ng","gambling";show=1},
					 {"C¸ch ch¬i","presentation";show=1}
			}

		SayTask(11105,tasks)
	else
		Talk(1,"no",11106)
	end;
end;

function presentation()
	Talk(1,"jieshao1",11107)
end;

function jieshao1()
	MsgBox(11108,"gambling","no")
end;


function gambling()
	CloseDialog()
	SetTask(76,0) -- Çå¿ÕÀÛ¼Æ×Ê½ğ
	SetTask{77,0} -- ³õÊ¼ÉèÖÃÎªÊä
	BigSmall() -- ´ò¿ªÒõÑôÊõ½çÃæ
end;

-- ÓÃ»§²Ù×÷ÏìÓ¦£¬sel Îª-1±íÊ¾È¡³ö½±½ğ 0,1£¬2£¬3·Ö±ğ´ú±íÏÂ×¢µÄÀàĞÍ
function Bet(sel)
CloseDialog()
	local Cash = {0,200,500,1000}
	local UTask_Cash = GetTask(76)
	local UTask_cp_Time=GetTask(75)
	local NowTime=SystemTime()
	local Name=GetName()
	if(sel == -1) then -- -1 ±íÊ¾È¡Ç®
		if (UTask_Cash>0)then
			Earn(GetTask(76))
			local  thisearn=GetTask(134)
			SetTask(134,thisearn+GetTask(76))
			Msg2Player("B¹n th¾ng ®­îc "..UTask_Cash..".")
			if (UTask_Cash>=100000)then
				AddGlobalCountNews("Ch¬i ©m d­¬ng, "..Name.."chíp m¾t ®· th¾ng ®­îc 10w, thËt khiÕn ng­êi ta ng­ìng mé!",3)
			end;
			SetTask(76, 0)
			SetTask(77, 0)
			return -1
		else
			SetTask(76, 0)
			SetTask(77, 0)
			return -1
		end;
	else	-- ÏÂ×¢
	  	if (Cash[sel+1] <= GetCash()) then -- ÓĞ×ã¹»µÄÇ®Ê±²Å×·¼ÓÏÂ×¢
			Pay(Cash[sel+1])
			local  thispay=GetTask(133)
			SetTask(133,thispay+Cash[sel+1])
		  	UTask_Cash = UTask_Cash + Cash[sel+1]
			SetTask(76, UTask_Cash)
		end;
		-- ²úÉúÊ¤¸º½á¹û
		if (UTask_cp_Time<NowTime)then
			if (random(1,10)>=5) then
				-- Êä
				SetTask(77, 0)
				UTask_Cash = 0
				SetTask(76, UTask_Cash)
				return 0
			else
				-- Ó®
				SetTask(77, 1)
				UTask_Cash = UTask_Cash * 2
				SetTask(76, UTask_Cash)
				return 1
			end;
		else
			if (random(1,10)>=6) then
				-- Êä
				SetTask(77, 0)
				UTask_Cash = 0
				SetTask(76, UTask_Cash)
				return 0
			else
				-- Ó®
				SetTask(77, 1)
				UTask_Cash = UTask_Cash * 2
				SetTask(76, UTask_Cash)
				return 1
			end;
		end;
	end;
  	
end;

-- ¿Í»§¶Ë²Ù×÷½áÊø
function Finished()               
	return GetTask(76)
end;

function no()
		CloseDialog()
end;
