exec(open('work/voice/effects.py').read().split('for name,keys')[0])
t=time(2.77)
rpm=np.interp(t,[0,.61,1.47,1.59,1.73,2.15,2.5],[116,192,84,72,108,62,49])
phase=tau*np.cumsum(rpm*(1+.011*np.sin(t*19.2)))/R
growl=sum(np.sin(phase*i+.45*np.sin(phase*.5))/(i**.81) for i in range(1,13))
amp=np.interp(t,[0,.41,.79,1.59,1.72,2.14,2.34,2.77],[0,.55,.84,.55,.78,.37,.18,0])
export('motor',(.45*growl+noise(t,85,320)*.4+.08*noise(t,400,2600)+.14*np.sin(phase*5.48))*amp)
t=time(.35)
export('step',noise(t,180,3350)*np.exp(-15*t)+noise(t,46,161)*np.exp(-10*t),.68)
