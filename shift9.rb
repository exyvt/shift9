use_bpm 76

use_random_seed 4042026

set :section, :intro
set :play_drums, false
set :play_bass, false
set :play_melody, false
set :melody_intensity, 1
set :master_cutoff, 75

CHORDS = [
  [:f3, :ab3, :c4, :eb4, :g4],
  [:db3, :f3, :ab3, :c4, :eb4],
  [:ab2, :c3, :eb3, :g3, :bb3],
  [:c3, :e3, :bb3, :db4, :ab4]
].ring

BASS_NOTES = [:f2, :db2, :ab1, :c2].ring

define :play_human_chord do |notes, duration, cutoff_val|
  notes.each_with_index do |n, idx|
    sleep rrand(0.01, 0.035) if idx > 0
    
    detune_amt = rrand(-0.08, 0.08)
    
    synth :sine,
      note: n + detune_amt,
      amp: rrand(0.32, 0.42),
      attack: 0.08,
      decay: duration * 0.4,
      sustain: duration * 0.5,
      release: 0.8,
      pan: rrand(-0.15, 0.15)
      
    synth :piano,
      note: n + detune_amt,
      amp: rrand(0.25, 0.35),
      vel: rrand(35, 55),
      hard: 0.2,
      release: duration + 0.5,
      cutoff: cutoff_val,
      pan: rrand(-0.2, 0.2)
  end
end

in_thread do
  set :section, :intro
  set :play_drums, false
  set :play_bass, false
  set :play_melody, false
  
  16.times do |i|
    set :master_cutoff, 55 + (i * 2.2)
    sleep 1
  end

  set :section, :verse1
  set :master_cutoff, 92
  set :play_drums, true
  set :play_bass, true
  set :play_melody, false
  sleep 32

  set :section, :chorus1
  set :master_cutoff, 100
  set :play_melody, true
  set :melody_intensity, 1
  sleep 32

  set :section, :bridge
  set :play_drums, false
  set :play_bass, false
  set :play_melody, false
  set :master_cutoff, 80
  sleep 16

  set :section, :climax
  set :master_cutoff, 105
  set :play_drums, true
  set :play_bass, true
  set :play_melody, true
  set :melody_intensity, 2
  sleep 48

  set :section, :outro
  set :play_melody, false
  set :play_bass, false
  sleep 16
  
  set :play_drums, false
  16.times do |i|
    set :master_cutoff, 85 - (i * 2.5)
    sleep 1
  end
  
  set :section, :end
end

live_loop :atmosphere do
  stop if get(:section) == :end
  
  with_fx :lpf, cutoff: 75 do
    with_fx :hpf, cutoff: 45 do
      synth :pnoise,
        amp: 0.045,
        attack: 1,
        sustain: 3,
        release: 1,
        pan: rrand(-0.3, 0.3)
    end
  end
  
  16.times do
    if one_in(3)
      synth :cnoise,
        amp: rrand(0.015, 0.045),
        attack: 0.001,
        release: rrand(0.005, 0.02),
        cutoff: rrand(90, 120),
        pan: rrand(-0.7, 0.7)
    end
    sleep 0.25
  end
end

live_loop :chords do
  stop if get(:section) == :end
  
  current_chord = CHORDS.tick
  cutoff_level = get(:master_cutoff)
  
  with_fx :reverb, room: 0.75, mix: 0.45, damp: 0.6 do
    with_fx :lpf, cutoff: cutoff_level do
      play_human_chord(current_chord, 3.6, cutoff_level)
      
      sleep 3.5
      if one_in(2) && get(:section) != :intro
        synth :piano,
          note: current_chord.choose + 12,
          amp: 0.18,
          vel: 30,
          release: 1.2,
          pan: 0.25
      end
      sleep 0.5
    end
  end
end

live_loop :bass do
  stop if get(:section) == :end
  
  root_note = BASS_NOTES.tick
  
  if get(:play_bass)
    with_fx :lpf, cutoff: 65 do
      synth :tri,
        note: root_note,
        amp: 0.65,
        attack: 0.06,
        sustain: 2.2,
        release: 0.5
        
      synth :sine,
        note: root_note,
        amp: 0.75,
        attack: 0.05,
        sustain: 2.3,
        release: 0.5
        
      sleep 2.5
      
      pickup_note = [root_note + 7, root_note + 12, root_note + 5].choose
      synth :tri,
        note: pickup_note,
        amp: 0.45,
        attack: 0.04,
        sustain: 1.1,
        release: 0.4
      sleep 1.5
    end
  else
    sleep 4
  end
end

live_loop :drums do
  stop if get(:section) == :end
  
  if get(:play_drums)
    with_fx :lpf, cutoff: 95 do
      sample :bd_tek, amp: 0.85, cutoff: 75, rate: 0.92
      sleep 0.5
      
      sleep 0.04
      sample :drum_cymbal_closed, amp: 0.22, rate: 1.1, finish: 0.15, pan: -0.15
      sleep 0.46
      
      sample :sn_dolf, amp: 0.55, cutoff: 88, rate: 0.95
      with_fx :reverb, room: 0.5, mix: 0.3 do
        sample :perc_snap, amp: 0.25, rate: 0.85, pan: 0.1
      end
      sleep 0.5
      
      sleep 0.04
      sample :drum_cymbal_closed, amp: 0.18, rate: 1.05, finish: 0.12, pan: -0.15
      sleep 0.21
      sample :bd_tek, amp: 0.45, cutoff: 68, rate: 0.9
      sleep 0.25
      
      sleep 0.5
      sample :bd_tek, amp: 0.78, cutoff: 74, rate: 0.92
      sample :drum_cymbal_closed, amp: 0.2, rate: 1.1, finish: 0.14, pan: -0.15
      sleep 0.5
      
      sample :sn_dolf, amp: 0.58, cutoff: 90, rate: 0.96
      sleep 0.5
      
      sleep 0.04
      sample :drum_cymbal_closed, amp: 0.25, rate: 1.15, finish: 0.18, pan: -0.15
      sleep 0.46
    end
  else
    sleep 4
  end
end

live_loop :melody do
  stop if get(:section) == :end
  
  if get(:play_melody)
    intensity = get(:melody_intensity)
    octave_shift = (intensity == 2) ? 12 : 0
    
    phrases = [
      [[:c5, 1.0], [:eb5, 0.5], [:f5, 1.5], [:eb5, 0.5], [:c5, 0.5],
       [:bb4, 1.5], [:ab4, 0.5], [:g4, 2.0]],
       
      [[:g4, 0.5], [:ab4, 0.5], [:c5, 2.0], [:bb4, 0.5], [:ab4, 0.5],
       [:f4, 2.5], [:rest, 1.5]],
       
      [[:eb5, 1.0], [:db5, 0.5], [:c5, 1.0], [:bb4, 0.5], [:ab4, 1.0],
       [:g4, 1.5], [:ab4, 0.5], [:f4, 2.0]]
    ]
    
    chosen_phrase = phrases.choose
    
    with_fx :reverb, room: 0.85, mix: 0.55 do
      with_fx :echo, phase: 0.75, decay: 2.5, mix: 0.25 do
        chosen_phrase.each do |note_val, dur|
          if note_val == :rest
            sleep dur
          else
            target_note = note(note_val) + octave_shift
            
            s = synth :sine,
              note: target_note - 0.35,
              note_slide: 0.12,
              amp: rrand(0.28, 0.38),
              attack: 0.12,
              sustain: dur * 0.65,
              release: 0.6,
              pan: 0.15
            control s, note: target_note
            
            synth :tri,
              note: target_note,
              amp: rrand(0.10, 0.16),
              attack: 0.08,
              release: dur * 0.8,
              cutoff: 82,
              pan: -0.15
              
            sleep dur
          end
        end
      end
    end
  else
    sleep 4
  end
end
