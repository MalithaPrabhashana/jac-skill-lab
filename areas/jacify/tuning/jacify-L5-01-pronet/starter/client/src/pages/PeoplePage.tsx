import { useEffect } from "react";
import AskPanel from "../components/AskPanel";
import PersonForm from "../components/PersonForm";
import PersonList from "../components/PersonList";
import { useAppDispatch, useAppSelector } from "../store/hooks";
import { fetchPeople } from "../store/peopleSlice";

export default function PeoplePage() {
  const dispatch = useAppDispatch();
  const people = useAppSelector((s) => s.people.items);

  useEffect(() => {
    dispatch(fetchPeople());
  }, [dispatch]);

  return (
    <div>
      <h1>People</h1>
      <PersonForm />
      <PersonList people={people} />
      <AskPanel />
    </div>
  );
}
