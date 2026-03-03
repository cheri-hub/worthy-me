# frozen_string_literal: true

# Daily Pills seed data
pills = [
  { content: 'O inconsciente é estruturado como uma linguagem.', author: 'Jacques Lacan' },
  { content: 'Onde estava o Id, deve advir o Ego.', author: 'Sigmund Freud' },
  { content: 'O homem está condenado a ser livre.', author: 'Jean-Paul Sartre' },
  { content: 'Conhece-te a ti mesmo.', author: 'Sócrates' },
  { content: 'A vida não examinada não vale a pena ser vivida.', author: 'Sócrates' },
  { content: 'O que não me destrói me fortalece.', author: 'Friedrich Nietzsche' },
  { content: 'A ansiedade é a vertigem da liberdade.', author: 'Søren Kierkegaard' },
  { content: 'Ser ou não ser, eis a questão.', author: 'William Shakespeare' },
  { content: 'Toda tarefa inacabada ocupa espaço na memória de trabalho.', author: 'Bluma Zeigarnik' },
  { content: 'O desejo do homem é o desejo do Outro.', author: 'Jacques Lacan' },
  { content: 'Não existe amor, existem provas de amor.', author: 'Jean Cocteau' },
  { content: 'A repetição não é algo que o sujeito faz: é algo que o domina.', author: 'Jacques Lacan' },
  { content: 'O silêncio é a linguagem do inconsciente.', author: 'Carl Gustav Jung' },
  { content: 'A cura é saber o que se quer.', author: 'Jacques Lacan' },
  { content: 'Torna-te quem tu és.', author: 'Friedrich Nietzsche' }
]

pills.each do |pill|
  DailyPill.find_or_create_by!(content: pill[:content]) do |p|
    p.author = pill[:author]
  end
end

puts "Seeded #{DailyPill.count} daily pills."
