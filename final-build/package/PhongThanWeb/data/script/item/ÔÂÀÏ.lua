--description: ÔÂÀÏ
--author: yichuan
--date: 2004/7/27

function main()
		    if(GetTeamSize()==2)then
				local  MyIndex=PlayerIndex
				for i=0,15 do 
						local  n=GetTeamMember(i)
					
						if(n==-1)or(n==MyIndex)then
						else
								if(GetLevel()>=1)then          --ÅĞ¶ÏÁ½¸öÈËÒÑ¾­½á»é
										PlayerIndex=n
										if(GetLevel()>=1)then          --ÅĞ¶ÏÁ½¸öÈËÒÑ¾­½á»é
												Talk(3,"start_2","§Çu tiªn ta sÏ chøng h«n cho 2 ng­êi. C¸c ng­êi h·y ®Õn tr­íc t­îng N÷ Oa tuyªn thÖ kÕt thµnh phu phô.","Sau ®ã, T©n Lang sÏ c­ìi ngùa, T©n N­¬ng ngåi kiÖu ®i d¹o quanh trong thµnh. Sau khi phu thª cÇu nguyÖn bªn Høa NguyÖn th¹ch xong, h«n lÔ kÕt thóc.","B©y giê, h«n lÔ chİnh thøc b¾t ®Çu!")
												PlayerIndex=MyIndex
												Talk(3,"start_1","§Çu tiªn ta sÏ chøng h«n cho 2 ng­êi. C¸c ng­êi h·y ®Õn tr­íc t­îng N÷ Oa tuyªn thÖ kÕt thµnh phu phô.","Sau ®ã, T©n Lang sÏ c­ìi ngùa, T©n N­¬ng ngåi kiÖu ®i d¹o quanh trong thµnh. Sau khi phu thª cÇu nguyÖn bªn Høa NguyÖn th¹ch xong, h«n lÔ kÕt thóc.","B©y giê, h«n lÔ chİnh thøc b¾t ®Çu!")
										else
												Say("Ng­¬i ph¶i dÉn c¶ ı trung nh©n ®Õn, ta míi cã thÓ chøng h«n cho c¸c ng­¬i ®­îc.",0)
												PlayerIndex=MyIndex
												Say("Ng­¬i ph¶i dÉn c¶ ı trung nh©n ®Õn, ta míi cã thÓ chøng h«n cho c¸c ng­¬i ®­îc.",0)
										end;
								else
									Say("Ng­¬i ph¶i dÉn c¶ ı trung nh©n ®Õn, ta míi cã thÓ chøng h«n cho c¸c ng­¬i ®­îc.",0)
								end;
						end;
				end;
		end;
end;

function start_1()
				local  MyIndex=PlayerIndex
				thisname=GetName()
				for i=0,15 do 
						local  n=GetTeamMember(i)
						PlayerIndex=n
						thatname=GetName()
						Talk(4,"",": "..thatname..", dï giµu hay nghÌo, kháe m¹nh hay bÖnh tËt, thµnh c«ng hay thÊt b¹i, ng­¬i ®Òu muèn cïng "..thisname.." bªn nhau?",thatname..": Ta ®ång ı.",": "..thisname..", dï giµu hay nghÌo, kháe m¹nh hay bÖnh tËt, thµnh c«ng hay thÊt b¹i, ng­¬i ®Òu muèn cïng "..thatname.." bªn nhau?",thisname..": Ta ®ång ı.")
						PlayerIndex=MyIndex
						Talk(4,"",": "..thisname..", dï giµu hay nghÌo, kháe m¹nh hay bÖnh tËt, thµnh c«ng hay thÊt b¹i, ng­¬i ®Òu muèn cïng "..thatname.." bªn nhau?",thisname..": Ta ®ång ı.",": "..thatname..", dï giµu hay nghÌo, kháe m¹nh hay bÖnh tËt, thµnh c«ng hay thÊt b¹i, ng­¬i ®Òu muèn cïng "..thisname.." bªn nhau?",thatname..": Ta ®ång ı.")
				end;
end;

function start_2()
				local  MyIndex=PlayerIndex
				thisname=GetName()
				for i=0,15 do 
						local  n=GetTeamMember(i)
						PlayerIndex=n
						thatname=GetName()
						Talk(4,"",": "..thatname..", dï giµu hay nghÌo, kháe m¹nh hay bÖnh tËt, thµnh c«ng hay thÊt b¹i, ng­¬i ®Òu muèn cïng "..thisname.." bªn nhau?",thatname..": Ta ®ång ı.",": "..thisname..", dï giµu hay nghÌo, kháe m¹nh hay bÖnh tËt, thµnh c«ng hay thÊt b¹i, ng­¬i ®Òu muèn cïng "..thatname.." bªn nhau?",thisname..": Ta ®ång ı.")
						PlayerIndex=MyIndex
						Talk(4,"",": "..thisname..", dï giµu hay nghÌo, kháe m¹nh hay bÖnh tËt, thµnh c«ng hay thÊt b¹i, ng­¬i ®Òu muèn cïng "..thatname.." bªn nhau?",thisname..": Ta ®ång ı.",": "..thatname..", dï giµu hay nghÌo, kháe m¹nh hay bÖnh tËt, thµnh c«ng hay thÊt b¹i, ng­¬i ®Òu muèn cïng "..thisname.." bªn nhau?",thatname..": Ta ®ång ı.")
				end;
end;

function marry()
				local MyIndex=PlayerIndex
				for i=0,15 do 
						local  n=GetTeamMember(i)
						PlayerIndex=n
						Talk(2,"","Ta lÊy danh nghÜa cña N÷ Oa, tuyªn bè cho 2 ng­¬i trë thµnh phu phô!","Høa NguyÖn th¹ch ë gÇn cæng cña TriÒu Ca, c¸c ng­¬i cã thÓ ®Õn ®ã ®Ó cÇu nguyÖn nguyÖn ­íc cña m×nh.")
						SetTask(9,1)
						if(GetSex()==1)then
								PolyMorph(92,0,2,12,0)     --±äÉíÎª½Î×Ó
						else
								PolyMorph(92,0,2,12,0)     --±äÉíÎªÆïÂí
						end;
						PlayerIndex=MyIndex
						Talk(2,"","Ta lÊy danh nghÜa cña N÷ Oa, tuyªn bè cho 2 ng­¬i trë thµnh phu phô!","Høa NguyÖn th¹ch ë gÇn cæng cña TriÒu Ca, c¸c ng­¬i cã thÓ ®Õn ®ã ®Ó cÇu nguyÖn nguyÖn ­íc cña m×nh.")
						SetTask(9,1)
						if(GetSex()==1)then
								PolyMorph(92,0,2,12,0)    --±äÉíÎª½Î×Ó
						else
								PolyMorph(92,0,2,12,0)    --±äÉíÎªÆïÂí
						end;
				end;
end;
